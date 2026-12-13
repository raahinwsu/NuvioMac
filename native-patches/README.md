# Native library patches

## nettle 3.9.1: Apple Silicon crypto detection

nettle's "fat" build picks between plain C and ARM64 crypto-instruction code at load time, but 3.9.1 only detects CPU features on Linux and OpenBSD. On macOS it finds none and decrypts every HTTPS stream (AES-GCM) in plain C. `nettle-3.9.1-darwin-arm64-detect.patch` reads the `hw.optional.arm.FEAT_AES`, `FEAT_PMULL`, `FEAT_SHA1` and `FEAT_SHA256` sysctls instead.

Rebuild the drop-in `libnettle.8.dylib` on an Apple Silicon Mac:

```bash
curl -LO https://ftp.gnu.org/gnu/nettle/nettle-3.9.1.tar.gz
tar xzf nettle-3.9.1.tar.gz
cd nettle-3.9.1
patch -p1 < ../native-patches/nettle-3.9.1-darwin-arm64-detect.patch
MACOSX_DEPLOYMENT_TARGET=12.0 ./configure --enable-fat --disable-public-key \
  --disable-documentation --disable-openssl --enable-shared --disable-static \
  CFLAGS="-O2 -arch arm64 -mmacosx-version-min=12.0" \
  LDFLAGS="-Wl,-install_name,@rpath/libnettle.8.dylib"
make -j8 libnettle.dylib
cp libnettle.dylib ../composeApp/src/desktopMain/native/macos/runtime/arm64/libnettle.8.dylib
```

Check it from the repository root:

```bash
NETTLE_FAT_VERBOSE=1 python3 -c "import ctypes; ctypes.CDLL('composeApp/src/desktopMain/native/macos/runtime/arm64/libnettle.8.dylib')"
```

It should print `enabling hardware accelerated AES encrypt/decrypt code` and `enabling hardware-accelerated polynomial multiply code`.
