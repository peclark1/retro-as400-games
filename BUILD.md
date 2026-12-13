# Source and build notes — v0.9

Download the [complete corresponding source archive](source/as400-games-v09-source.tar.gz). It is extracted from sequence 9 (SOURCES) of the current distribution tape. The same archive, including license notices, is embedded in the tape. Unpack on a development host:

```sh
mkdir arcade-v09-source
tar -xzf as400-games-v09-source.tar.gz -C arcade-v09-source
cd arcade-v09-source
```

The archive contains the current native source tree, build tools, manifest, game data and documentation. Follow its `docs/BUILD.md` for the native V1R1 compilation and tape build procedure, including the exact checksum of the published v0.8 cartridge used as the build input. The current distribution uses eight native SAVLIB sequences plus the corresponding source archive. The published v0.9 cartridge is delivered gzip-compressed; the SHA-256 in [SHA256SUMS.txt](SHA256SUMS.txt) applies to the decompressed SIMH tape.

The independent source archive is provided alongside the binary download so GPL corresponding source is available without an AS/400 or tape reader. Wander's editable upstream world inputs and port/build sources are in the archive. Preserve their licenses when redistributing. See [licensing](docs/RELEASE-LICENSING.md).

The repository's older browsable source tree and component media are historical development references. Use the corresponding source archive for current build inputs. The previous public source and runtime distribution is available in the [v0.7 tag](https://github.com/peclark1/retro-as400-games/tree/v0.7), including its original build instructions.
