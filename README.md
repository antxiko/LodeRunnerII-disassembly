# Lode Runner II - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Lode Runner II** (Compile / Sony, 1985) for the MSX, a 32 KB cartridge.

- **100 %** of the binary explained: 12,369 bytes of code and 20,399 of named data; not one byte unassigned.
- **40.2 %** of the instructions commented, 733 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- All 50 levels, whole, with their false bricks and hidden ladders: [THE LEVELS](docs/THE-LEVELS.md).
- The name that appears with three keys at once and the signature nobody reads: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/LodeRunnerII-disassembly/>
(in Spanish: <https://antxiko.github.io/LodeRunnerII-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `loderunner2.rom` (sha1 `4b04574b...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
