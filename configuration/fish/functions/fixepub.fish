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
        set -l out (string replace -ri '\.epub$' '' -- $src)-fixed.epub
        if test -e "$out"
            echo "skipped (already exists): $out" >&2
            set failed 1
            continue
        end
        # mimetype must be the first entry, uncompressed
        if fish -c 'cd $argv[1]; and zip -qX0 $argv[2] mimetype; and zip -qXr9D $argv[2] . -x mimetype -x "*.DS_Store"' -- "$src" "$out"
            echo "created: $out"
        else
            echo "failed: $book" >&2
            rm -f -- "$out"
            set failed 1
        end
    end
    return $failed
end
