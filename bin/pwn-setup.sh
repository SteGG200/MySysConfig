#!/usr/bin/env bash
# This script sets up the environment for pwn challenges.

set -e

NAME="$1"
read -r -d '' RUN_PY << 'EOF' || true
#!/usr/bin/env python
from pwn import *

TARGET = "./bin/"
LIBC = "./lib/libc.so.6"

exe = ELF(TARGET)
libc = ELF(LIBC, checksec=False) if os.path.exists(LIBC) else None

context.terminal = [
    "kitty",
    "@",
    "launch",
    "--type=os-window",
    "--cwd=current",
    "sh",
    "-c",
]
context.log_level = "debug"
context.arch = "amd64"
context.binary = exe

gdbscript = """
di connect
di sync
c
"""


def conn() -> remote | process:
    if args.REMOTE:
        return remote("", 9876)
    elif args.LOCAL:
        return process(TARGET)
    else:
        return gdb.debug(TARGET, gdbscript, env={"SHELL": "/bin/sh"})


target = conn()

target.interactive()
EOF

read -r -d '' MAKEFILE << 'EOF' || true
CC := gcc
CCFLAGS := -g

TARGET := $(shell find ./bin -type f ! -name '*.*')
LIBC := $(shell find ./lib -type f -name "libc*.so*")
LD := $(shell find . -type f -name "ld-*.so*")

.PHONY: init
init:
	pwninit --bin ${TARGET} --libc ${LIBC} --no-template
	rm -f ${TARGET}
	mv ${TARGET}_patched ${TARGET}

.PHONY: check
check:
	file ${TARGET}
	checksec ${TARGET}
	seccomp-tools dump ${TARGET} > secomp.log

.PHONY: patch
patch:
	patchelf --set-interpreter ${LD} --force-rpath --set-rpath ./lib ${TARGET}

.PHONY: dump
dump:
	objdump -D ${TARGET} -M intel > dump.log
	strings ${TARGET} > strings.log

.PHONY: type
type: lib/types.o

lib/types.o: types.c
	$(CC) $(CCFLAGS) -c $< -o $@

.PHONY: gdb
gdb:
	gdb -q ${TARGET} -x init.gdb

.PHONY: clean
clean:
	rm bin/* -rf
	rm lib/* -rf
	rm -f ${LD}
	rm -f dump.log strings.log
	rm -f .gdb_history
	echo "" > types.c
EOF

read -r -d '' PYRIGHT << 'EOF' || true
{
	"reportMissingTypeStubs": false,
	"reportWildcardImportFromLibrary": false,
	"reportUnknownMemberType": false,
	"reportUnknownVariableType": false,
	"reportUnusedCallResult": false,
	"reportAny": false,
	"reportOptionalMemberAccess": false,
	"reportUnknownParameterType": false,
	"reportUnknownArgumentType": false,
	"reportMissingParameterType": false,
	"reportArgumentType": false,
	"reportExplicitAny": false
}
EOF

read -r -d '' GDB_INIT << 'EOF' || true
di connect
starti
# add-symbol-file ./lib/types.o 0
di sync
c
EOF

mkdir "$NAME"
cd "$NAME"

python3 -m venv .venv
source ./.venv/bin/activate
pip install pwntools

echo "$RUN_PY" > run.py
chmod +x run.py
echo "$MAKEFILE" > Makefile
echo "$PYRIGHT" > pyrightconfig.json
echo "$GDB_INIT" > init.gdb
touch writeup.md types.c
mkdir bin lib

echo "Setup complete in ./$NAME"
