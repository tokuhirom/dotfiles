#!/bin/sh
set -eu

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 OLD_MISE_PERL_VERSION NEW_MISE_PERL_VERSION" >&2
    exit 2
fi

old_perl="perl@$1"
new_perl="perl@$2"
cpanfile="$(dirname "$0")/../config/.config/mise/cpanfile"
cpanfile="$(cd "$(dirname "$cpanfile")" && pwd)/cpanfile"

tmpdir=$(mktemp -d)
trap 'rm -f "$tmpdir/old" "$tmpdir/new" "$tmpdir/missing" "$tmpdir/modules"; rmdir "$tmpdir"' EXIT

# packlist の配布物名と CPAN でインストールできる名前を対応させる。
# HTTP::Session は packlist 上では http::session なので、メタデータを参照する。
inventory() {
    mise exec "$1" -- perl -MConfig -MExtUtils::Installed -MJSON::PP -e '
        my %targets;
        for my $file (glob "$Config{installsitearch}/.meta/*/install.json") {
            open my $fh, "<", $file or die "$file: $!";
            my $meta = decode_json(do { local $/; <$fh> });
            my $name = $meta->{name} =~ s/-/::/gr;
            my ($module) = grep { lc($_) eq lc($name) } keys %{$meta->{provides}};
            $targets{$name} = $module // $meta->{pathname} // $name;
        }
        for my $dist (sort ExtUtils::Installed->new->modules) {
            next if $dist eq "Perl";
            print "$dist\t", ($targets{$dist} // $dist), "\n";
        }
    '
}

missing() {
    awk -F '\t' 'FILENAME == ARGV[1] { installed[$1] = 1; next } !installed[$1] { print $2 }' \
        "$tmpdir/new" "$tmpdir/old" > "$tmpdir/missing"
}

inventory "$old_perl" > "$tmpdir/old"
mise exec "$new_perl" -- cpanm --notest --installdeps --cpanfile "$cpanfile" .
inventory "$new_perl" > "$tmpdir/new"
missing

if [ -s "$tmpdir/missing" ]; then
    mise exec "$new_perl" -- xargs cpanm --notest < "$tmpdir/missing"
    inventory "$new_perl" > "$tmpdir/new"
    missing
fi

if [ -s "$tmpdir/missing" ]; then
    echo 'CPAN distributions still missing:' >&2
    cat "$tmpdir/missing" >&2
    exit 1
fi

printf 'All %s previous CPAN distributions are installed.\n' "$(wc -l < "$tmpdir/old" | tr -d ' ')"

# 配布物の更新で個別のモジュールが消えていないことも確認する。
mise exec "$old_perl" -- perl -MConfig -MFile::Find -e '
    my %modules;
    for my $root ($Config{installsitelib}, $Config{installsitearch}) {
        find({ no_chdir => 1, wanted => sub {
            my $path = $File::Find::name;
            my $arch = "$Config{installsitearch}/";
            if ($root ne $Config{installsitearch} && index($path, $arch) == 0) {
                return;
            }
            return unless $path =~ /\.pm\z/ && -f $path;
            $modules{substr($path, length($root) + 1)} = 1;
        } }, $root);
    }
    print "$_\n" for sort keys %modules;
' > "$tmpdir/modules"

mise exec "$new_perl" -- perl -ne '
    chomp;
    my $module = $_;
    unless (grep { -f "$_/$module" } @INC) {
        warn "Missing module: $module\n";
        $missing++;
    }
    END { exit 1 if $missing }
' "$tmpdir/modules"
printf 'All %s previous Perl module files are available.\n' "$(wc -l < "$tmpdir/modules" | tr -d ' ')"
