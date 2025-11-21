# Overlay to add xmrig-cuda package
final: prev:
let
  inherit (prev) lib fetchgit;
  # Use GCC 12 for CUDA compatibility (nvcc doesn't work well with newer GCC versions)
  cudaStdenv = prev.overrideCC prev.stdenv prev.gcc12;
in
{
  xmrig-cuda = cudaStdenv.mkDerivation {
    pname = "xmrig-cuda";
    version = "6.22.2";

    # Fetch from v6.22.1 tag (latest release compatible with xmrig 6.22.x)
    src = fetchgit {
      url = "https://github.com/xmrig/xmrig-cuda.git";
      rev = "v6.22.1";
      sha256 = "sha256-krS0ygKclXDLti24PDnBFUetOAYkYM8jty4C3PSOEWY=";
      fetchSubmodules = true;
    };

    nativeBuildInputs = with prev; [
      cmake
      git
      pkg-config
    ];

    buildInputs =
      with prev;
      [
        linuxPackages.nvidia_x11
      ]
      ++ (with prev.cudaPackages; [
        cudatoolkit
      ]);

    cmakeFlags = [
      # Support for multiple NVIDIA GPU architectures:
      # 50 = Maxwell (GTX 900 series)
      # 61 = Pascal (GTX 1060/1070/1080)
      # 70 = Volta (Titan V)
      # 75 = Turing (RTX 2000 series)
      # 80 = Ampere (RTX 3000 series)
      # 86 = Ampere (mobile RTX 3000)
      # 89 = Ada Lovelace (RTX 4000 series)
      "-DCUDA_ARCH=50;61;70;75;80;86;89"
    ];

    installPhase = ''
      mkdir -p $out/lib
      cp libxmrig-cuda.so $out/lib/
    '';

    meta = with lib; {
      description = "XMRig CUDA plugin for GPU mining";
      longDescription = ''
        CUDA plugin for XMRig, enabling GPU-accelerated cryptocurrency mining
        on NVIDIA graphics cards. Supports RandomX algorithm and variants.
      '';
      homepage = "https://github.com/xmrig/xmrig-cuda";
      license = licenses.gpl3Plus;
      platforms = platforms.linux;
      maintainers = [ ];
    };
  };
}

