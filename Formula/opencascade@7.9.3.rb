class OpencascadeAT793 < Formula
  desc "3D modeling and numerical simulation software for CAD/CAM/CAE"
  homepage "https://dev.opencascade.org/"
  url "https://github.com/Open-Cascade-SAS/OCCT/archive/refs/tags/V7_9_3.tar.gz"
  sha256 "5ecf094ec6b12d5413dfb851d8c3590c354058aee556e32e408bdfbf8c357d57"
  license "LGPL-2.1-only"
  revision 1
  compatibility_version 1

  # The first-party download page (https://dev.opencascade.org/release)
  # references version 7.5.0 and hasn't been updated for later maintenance
  # releases (e.g., 7.6.2, 7.5.2), so we check the Git tags instead. Release
  # information is posted at https://dev.opencascade.org/forums/occt-releases
  # but the text varies enough that we can't reliably match versions from it.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:[._]\d+)+(?:p\d+)?)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/freecad/freecad"
    manifest_sha256 "44c266839810bfb10f1bced7192cfed42ca40a1c866ba70884c131bb8c261572"
    sha256 cellar: :any, arm64_tahoe:   "9ea179cfc859cf0797dcf9a2bca18fd9fae4b83ad4f5fec0c587e782156fbf94"
    sha256 cellar: :any, arm64_sequoia: "2bda042f9644b333f9599da19d4d26533b38a2e3fbdd6212bee53bb1d1376a75"
    sha256 cellar: :any, arm64_linux:   "42dbf15545ad4e13dfe173c3ba2ebc6bda08e1880953e66910ff70debd25b20d"
    sha256 cellar: :any, x86_64_linux:  "7ab538f899f78b212ed88420cbfaf80dd9643d74df2b60648a4f2dcfc65667af"
  end

  keg_only :versioned_formula

  depends_on "cmake" => [:build, :test]
  depends_on "doxygen" => :build
  depends_on "rapidjson" => :build
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "tbb"

  uses_from_macos "tcl-tk" # FIXME: TCL 9 causes segfaults in `f3d`

  on_linux do
    depends_on "libglvnd"
    depends_on "libx11" # For OpenGL
    depends_on "mesa"
  end

  deny_network_access!

  def install
    # FreeImage has multiple CVEs and has been dropped by distros like Arch Linux
    # Ref: https://archlinux.org/todo/drop-freeimage/
    odie "FreeImage should not be a dependency!" if deps.map(&:name).include?("freeimage")

    args = %W[
      -DUSE_FREEIMAGE=OFF
      -DUSE_RAPIDJSON=ON
      -DUSE_TBB=ON
      -DINSTALL_DOC_Overview=ON
      -DBUILD_RELEASE_DISABLE_EXCEPTIONS=OFF
      -D3RDPARTY_FREETYPE_DIR=#{formula_opt_prefix("freetype")}
      -D3RDPARTY_RAPIDJSON_DIR=#{formula_opt_prefix("rapidjson")}
      -D3RDPARTY_RAPIDJSON_INCLUDE_DIR=#{formula_opt_include("rapidjson")}
      -D3RDPARTY_TBB_DIR=#{formula_opt_prefix("tbb")}
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    unless OS.mac?
      tcltk = Formula["tcl-tk"]
      libtk = tcltk.opt_lib/shared_library("libtcl#{tcltk.version.major}tk#{tcltk.version.major_minor}")
      libtcl = tcltk.opt_lib/shared_library("libtcl#{tcltk.version.major_minor}")
      args += %W[
        -D3RDPARTY_TCL_DIR:PATH=#{tcltk.opt_prefix}
        -D3RDPARTY_TK_DIR:PATH=#{tcltk.opt_prefix}
        -D3RDPARTY_TCL_INCLUDE_DIR:PATH=#{tcltk.opt_include}/tcl-tk
        -D3RDPARTY_TK_INCLUDE_DIR:PATH=#{tcltk.opt_include}/tcl-tk
        -D3RDPARTY_TCL_LIBRARY_DIR:PATH=#{tcltk.opt_lib}
        -D3RDPARTY_TK_LIBRARY_DIR:PATH=#{tcltk.opt_lib}
        -D3RDPARTY_TCL_LIBRARY:FILEPATH=#{libtcl}
        -D3RDPARTY_TK_LIBRARY:FILEPATH=#{libtk}
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # The soname / install name of libtbb and libtbbmalloc are versioned only
    # by the minor version (e.g., `libtbb.so.12`), but Open CASCADE's CMake
    # config files reference the fully-versioned filenames (e.g.,
    # `libtbb.so.12.11`).
    # This mandates rebuilding opencascade upon tbb's minor version updates.
    # To avoid this, we change the fully-versioned references to the minor-only
    # version. For example:
    #   libtbb.so.12.11 => libtbb.so.12
    #   libtbbmalloc.so.2.11 => libtbbmalloc.so.2
    #   libtbb.12.11.dylib => libtbb.12.dylib
    #   libtbbmalloc.2.11.dylib => libtbbmalloc.2.dylib
    # See also:
    #   https://github.com/Homebrew/homebrew-core/issues/129111
    #   https://dev.opencascade.org/content/cmake-files-macos-link-non-existent-libtbb128dylib
    tbb_regex = /
      libtbb
      (malloc)? # 1
      (\.so)? # 2
      \.(\d+) # 3
      \.(\d+) # 4
      (\.dylib)? # 5
    /x
    inreplace (lib/"cmake/opencascade").glob("*.cmake") do |s|
      s.gsub! tbb_regex, 'libtbb\1\2.\3\5', audit_result: false
    end

    bin.env_script_all_files(libexec, CASROOT: prefix)

    # NOTE: don't use pkgshare, OCCT always installs to share/opencascade
    prefix.install_symlink share/"opencascade/resources" => "src"
  end

  test do
    output = shell_output("#{bin}/DRAWEXE -b -c \"pload ALL\"")

    # Discard the first line ("DRAW is running in batch mode"), and check that the second line is "1"
    assert_equal "1", output.split("\n", 2)[1].chomp

    # Make sure hardcoded library name references in our CMake config files are valid.
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      set(CMAKE_CXX_STANDARD 11)
      project(test LANGUAGES CXX)
      find_package(OpenCASCADE REQUIRED)
      add_executable(test main.cpp)
      target_include_directories(test SYSTEM PRIVATE "${OpenCASCADE_INCLUDE_DIR}")
      target_link_libraries(test PRIVATE TKernel)
    CMAKE

    (testpath/"main.cpp").write <<~CPP
      #include <Quantity_Color.hxx>
      #include <Standard_Version.hxx>
      #include <iostream>
      int main() {
        Quantity_Color c;
        std::cout << "OCCT Version: " << OCC_VERSION_COMPLETE << std::endl;
        return 0;
      }
    CPP

    # keg_only: make sure we don't pick up a linked `opencascade`
    system "cmake", "-S", ".", "-B", "build", "-DOpenCASCADE_DIR=#{lib}/cmake/opencascade"
    system "cmake", "--build", "build"
    ENV.append_path "LD_LIBRARY_PATH", lib if OS.linux?
    assert_equal "OCCT Version: #{version}", shell_output("./build/test").chomp
  end
end
