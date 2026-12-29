function fixepub --description 'Zip unpacked (folder) EPUBs into normal .epub files'
    if test (count $argv) -eq 0
        echo "usage: fixepub Book.epub [More.epub ...]" >&2
        return 2
    end
    if not command -q zip
        echo "fixepub: zip is not installed" >&2
        return 1
    end
    set -l failed 0
    for book in $argv
        set -l src (path resolve -- $book)
        if not test -d "$src"
            echo "skipped (not a folder): $book" >&2
            set failed 1
            continue
        end
        if not test -f "$src/mimetype"; or not test -f "$src/META-INF/container.xml"
            echo "skipped (not an unpacked EPUB): $book" >&2
            set failed 1
            continue
        end
        # The fixed file takes the book's name; the folder is kept as .orig
        set -l out (string replace -ri '\.epub$' '' -- $src).epub
        set -l orig "$src"
        if test "$out" = "$src"
            set orig "$src.orig"
        end
        set -l tmp "$out.$fish_pid.tmp"
        set -l blocked
        for f in "$out" "$orig"
            if test "$f" != "$src"; and test -e "$f"
                set blocked "$f"
            end
        end
        if test -n "$blocked"
            echo "skipped (already exists): $blocked" >&2
            set failed 1
            continue
        end
        # mimetype must be the first entry, uncompressed
        if not fish -c 'cd $argv[1]; and zip -qX0 $argv[2] mimetype; and zip -qXr9D $argv[2] . -x mimetype -x "*.DS_Store"' -- "$src" "$tmp"
            echo "failed: $book" >&2
            rm -f -- "$tmp"
            set failed 1
            continue
        end
        if test "$orig" != "$src"; and not mv -- "$src" "$orig"
            echo "failed to rename: $book" >&2
            rm -f -- "$tmp"
            set failed 1
            continue
        end
        if mv -- "$tmp" "$out"
            echo "fixed: $out (original folder: $orig)"
        else
            echo "failed: fixed copy is at $tmp, original folder at $orig" >&2
            set failed 1
        end
    end
    return $failed
end
