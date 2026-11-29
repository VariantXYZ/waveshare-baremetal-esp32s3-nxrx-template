target="${1:-default}"
script_dir=$(realpath $(dirname $0))

make "$target" --always-make --dry-run \
  | grep -wE 'c\+\+|clang|gcc|g\+\+' \
  | grep -w '\-c' \
  | SCRIPT_DIR="$script_dir" awk '
      function json(s) {
        gsub(/\\/, "\\\\", s)
        gsub(/"/, "\\\"", s)
        gsub(/\t/, "\\t", s)
        gsub(/\r/, "\\r", s)
        gsub(/\n/, "\\n", s)
        return "\"" s "\""
      }
      BEGIN {
        dir = ENVIRON["SCRIPT_DIR"]
        print "["
      }
      {
        file = $0
        sub(/^.*[[:space:]]/, "", file)
        if (n++) printf ",\n"
        printf "{\"directory\":%s,\"command\":%s,\"file\":%s}", \
               json(dir), json($0), json(file)
      }
      END {
        print "\n]"
      }
    ' > compile_commands.json