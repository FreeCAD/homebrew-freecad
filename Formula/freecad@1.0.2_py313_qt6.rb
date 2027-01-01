# SPDX-License-Identifier: LGPL-2.1-or-later
# SPDX-FileNotice: Part of the FreeCAD project.

class FreecadAT102Py313Qt6 < Formula
  desc "Parametric 3D modeler"
  homepage "https://freecad.org/"
  url "https://github.com/FreeCAD/FreeCAD/archive/refs/tags/1.0.2.tar.gz"
  sha256 "228ee52f00627c7d8fa61998179deb01865ece69390829feb1300228d24f7e9e"
  license "GPL-2.0-only"
  revision 6

  # populate version info lost from tarball ie. because not .git dir
  # NOTE: run the below 2 cmds in the git clone of the fc src dir
  # 1. `git rev-parse --short 1.1.3` wcref
  # 2. `git log -1 --format=%ci 1.1.3` wcdate
  PY_VER = "3.13".freeze
  VERSION_COMMIT_REF = "916c9d3".freeze
  VERSION_COMMIT_DATE = "2025-09-26 23:31:58 +0000".freeze

  bottle do
    root_url "https://ghcr.io/v2/freecad/freecad"
    sha256 cellar: :any, arm64_tahoe:   "4abfa0021ab76ca15b83152e7978912279aea820f8cbad59371bc7923b118a64"
    sha256 cellar: :any, arm64_sequoia: "c5ef023c642667e2d9f9dc1956d31c90ba63f788086a3de5216ae4b3c823819b"
    sha256 cellar: :any, arm64_sonoma:  "8b318907ea69f8452955d9bd220810af59c1fa339b3983a07f7a7b511c1c2516"
    sha256               x86_64_linux:  "c8594608887439f0d22cbbf62f57b83440d3876d1521ad78bc9d056d1be934fe"
  end

  keg_only :versioned_formula

  depends_on "cmake" => :build
  depends_on "gcc" => :build
  depends_on "ninja" => :build
  depends_on "pkg-config" => :build
  depends_on "swig" => :build
  depends_on "boost"
  depends_on "cups"
  depends_on "cython"
  depends_on "doxygen"
  depends_on "expat"
  depends_on "fmt"
  depends_on "freecad/freecad/calculix@2.23"
  depends_on "freecad/freecad/coin3d@4.0.8_py313_qt6"
  depends_on "freecad/freecad/fc_bundle_py313_qt6"
  depends_on "freecad/freecad/med-file@5.0.0_py313"
  depends_on "freecad/freecad/netgen@6.2.2601"
  depends_on "freecad/freecad/opencascade@7.9.3"
  depends_on "freecad/freecad/pyside6_py313"
  depends_on "freecad/freecad/vtk@9.5.2_py313"
  depends_on "freeimage"
  depends_on "freetype"
  depends_on "glew"
  depends_on "hdf5"
  depends_on "icu4c@79"
  depends_on "libaec"
  depends_on "libomp"
  depends_on "nlohmann-json"
  depends_on "numpy"
  depends_on "orocos-kdl"
  depends_on "pcl"
  depends_on "pybind11"
  depends_on "python@3.13"
  depends_on "qt"
  depends_on "qtbase"
  depends_on "qtsvg"
  depends_on "qttools"
  depends_on "tbb"
  depends_on "vtk"
  depends_on "vulkan-headers"
  depends_on "webp"
  depends_on "xerces-c"
  depends_on "yaml-cpp"
  depends_on "zlib-ng-compat"

  on_macos do
    depends_on macos: :ventura # because qt v6
  end

  on_linux do
    depends_on "lld" => :build
    depends_on "fontconfig"
    depends_on "libglvnd"
    depends_on "libx11"
    depends_on "llvm"
    depends_on "mesa"
    depends_on "mesa-glu"
    depends_on "open-mpi"
    depends_on "openblas"
  end

  resource "ondselsolver" do
    url "https://github.com/Ondsel-Development/OndselSolver/archive/09d6175a2ba69e7016fcecc4f384946a2f84f92d.tar.gz"
    sha256 "890fb6ddeb1b42face95854689ff7b96c926c368b7d616d9e31e4b35f79ddde8"
  end

  resource "googletest" do
    url "https://github.com/google/googletest/releases/download/v1.15.2/googletest-1.15.2.tar.gz"
    sha256 "7b42b4d6ed48810c5362c265a17faebe90dc2373c885e5216439d37927f02926"
  end

  resource "msgsl" do
    url "https://github.com/microsoft/GSL/archive/refs/tags/v4.1.0.tar.gz"
    sha256 "0a227fc9c8e0bf25115f401b9a46c2a68cd28f299d24ab195284eb3f1d7794bd"
  end

  # NOTE: ipatch, ie. local patch `url "file:///#{HOMEBREW_PREFIX}/Library/Taps/freecad/homebrew-freecad/patches/`
  # run `brew cleanup` when editing local patch files on each subsequent `brew install`
  #---

  # fix bld with qt v6.11
  patch do
    url "https://github.com/FreeCAD/FreeCAD/commit/3afc58c6be7a6441e91bf474755edf78880beb1f.patch?full_index=1"
    sha256 "0dc578332bb051d259d77773362f3d6e0daf7be9c764cc3e6d6adf29f4658a93"
  end

  # fix build with newer versions of PCL ie. >= 1.15
  patch do
    url "https://github.com/freecad/freecad/commit/d9e731ca94abc14808ebeed208617116f6d5ea4a.patch?full_index=1"
    sha256 "e6d403d2a31333c5a5579cc43a921d4674e3880384a59d760fdd9e4d125aa1ee"
  end

  # fix build with netgen v6.2.2601 or newer
  patch do
    url "https://github.com/FreeCAD/FreeCAD/commit/e595cc49f2655718f5e6202b8e3c4dde273bb692.patch?full_index=1"
    sha256 "7d0192ed401f256597e40a4c287f18ff69a4f89cb84d1e7db92d89aa44b01178"
  end

  patch do
    url "https://raw.githubusercontent.com/FreeCAD/homebrew-freecad/9fc9f20790799beb411e638f87a31b76a34d29e2/patches/freecad%401.0.2_py313_qt6-fix-bld-with-boost-v189.patch"
    sha256 "d9d04550d78a930078be1c3507272bccdb80394ef7e299e361b34d75b110b110"
  end

  # fix build with eigen v5
  patch do
    url "https://github.com/FreeCAD/FreeCAD/commit/378dd20b0a68a02b821610ffe3af379168507913.patch?full_index=1"
    sha256 "b9f3d31a0308d3a7c13e87db573a34884698fef32f2bae8ff8587f0cd3871e0f"
  end

  patch do
    url "https://raw.githubusercontent.com/FreeCAD/homebrew-freecad/e78eeda91a16658ce4954114b5fdb85b7e72e774/patches/freecad%400.21.2_py310-hdf5-fix-cmake-reruns.patch"
    sha256 "b1becbdc867e96aa1bfe8d8fd1c1b01053b2ce5d1d9483cd0ed19b2d2c6f387f"
  end

  patch do
    url "https://raw.githubusercontent.com/FreeCAD/homebrew-freecad/1fde4f693950d77e8617c08921d50c1aba3f0a56/patches/freecad-0.20.2-cmake-find-xercesc.patch"
    sha256 "adb30f5d723672d1d54db4a236bce8a85e9bc9d0667ef88a7360e4cae1bb27c9"
  end

  patch do
    on_linux do
      url "https://raw.githubusercontent.com/FreeCAD/homebrew-freecad/0e3bdef3b239a1f81e07bf774ae799819f3cea90/patches/freecad%401.0.0_py312-linuxbrew-fix-missing-headers.patch"
      sha256 "7c7e0376e676096d32bbf05e23ab10556e50ef54effff7777d325bda490dde11"
    end
  end

  def install
    hbp = HOMEBREW_PREFIX

    # NOTE: `which` cmd is not installed by default on every OS
    # ENV["PYTHON"] = which("python3.10")
    #------------
    ENV["PYTHON"] = formula_opt_bin("python@#{PY_VER}")/"python#{PY_VER}"

    # Get the Python includes directory without duplicates
    py_inc_output = `python#{PY_VER}-config --includes`
    py_inc_dirs = py_inc_output.scan(/-I([^\s]+)/).flatten.uniq
    py_inc_dir = py_inc_dirs.join(" ")

    py_lib_path = if OS.mac?
      `python#{PY_VER}-config --configdir`.strip + "/libpython#{PY_VER}.dylib"
    else
      `python#{PY_VER}-config --configdir`.strip + "/libpython#{PY_VER}.a"
    end

    puts "----------------------------------------------------"
    puts "PYTHON=#{ENV["PYTHON"]}"
    puts "PYTHON_INCLUDE_DIR=#{py_inc_dir}"
    puts "PYTHON_LIBRARY=#{py_lib_path}"

    # NOTE: apple's clang & clang++ don not provide batteries for open-mpi
    # NOTE: when setting the compilers to brews' llvm, set the cmake_ar linker as well
    # ENV["CC"] = Formula["llvm"].opt_bin/"clang"
    # ENV["CXX"] = Formula["llvm"].opt_bin/"clang++"

    ENV.delete("CMAKE_PREFIX_PATH") # Clear existing paths
    puts "----------------------------------------------------"
    puts "CMAKE_PREFIX_PATH=#{ENV["CMAKE_PREFIX_PATH"]}"
    puts "CMAKE_PREFIX_PATH Datatype: #{ENV["CMAKE_PREFIX_PATH"].class}"
    puts "----------------------------------------------------"
    puts "homebrew prefix: #{hbp}"
    puts "prefix: #{prefix}"
    puts "rpath: #{rpath}"

    ENV.remove "PATH", formula_opt_prefix("qt@5")/"bin"
    # ENV.remove "PATH", Formula["pyqt"].opt_prefix/"bin"
    puts "PATH=#{ENV["PATH"]}"

    cmake_prefix_paths = []
    # cmake_prefix_paths << Formula["llvm"].prefix
    cmake_prefix_paths << Formula["boost"].prefix
    cmake_prefix_paths << Formula["calculix@2.23"].prefix
    cmake_prefix_paths << Formula["coin3d@4.0.7_py313_qt6"].prefix
    cmake_prefix_paths << Formula["cups"].prefix
    cmake_prefix_paths << Formula["double-conversion"].prefix
    cmake_prefix_paths << Formula["doxygen"].prefix
    cmake_prefix_paths << Formula["eigen"].prefix
    cmake_prefix_paths << Formula["expat"].prefix
    cmake_prefix_paths << Formula["fmt"].prefix
    cmake_prefix_paths << Formula["freeimage"].prefix
    cmake_prefix_paths << Formula["freetype"].prefix
    cmake_prefix_paths << Formula["glew"].prefix
    cmake_prefix_paths << Formula["hdf5"].prefix
    cmake_prefix_paths << Formula["icu4c@79"].prefix
    cmake_prefix_paths << Formula["libjpeg-turbo"].prefix
    cmake_prefix_paths << Formula["libaec"].prefix
    cmake_prefix_paths << Formula["libomp"].prefix
    cmake_prefix_paths << Formula["libpng"].prefix
    cmake_prefix_paths << Formula["libtiff"].prefix
    cmake_prefix_paths << Formula["lz4"].prefix
    cmake_prefix_paths << Formula["med-file@5.0.0_py313"].prefix
    cmake_prefix_paths << Formula["netgen@6.2.2601"].prefix
    cmake_prefix_paths << Formula["nlohmann-json"].prefix
    cmake_prefix_paths << Formula["opencascade@7.9.3"].prefix
    cmake_prefix_paths << Formula["orocos-kdl"].prefix
    cmake_prefix_paths << Formula["pcl"].prefix
    cmake_prefix_paths << Formula["pkg-config"].prefix
    cmake_prefix_paths << Formula["pugixml"].prefix
    cmake_prefix_paths << Formula["pybind11"].prefix
    cmake_prefix_paths << Formula["pyside6_py313"].prefix
    cmake_prefix_paths << Formula["qt"].prefix
    cmake_prefix_paths << Formula["qtbase"].prefix
    cmake_prefix_paths << Formula["qtsvg"].prefix
    cmake_prefix_paths << Formula["qttools"].prefix
    cmake_prefix_paths << Formula["swig"].prefix
    cmake_prefix_paths << Formula["tbb"].prefix
    cmake_prefix_paths << Formula["utf8cpp"].prefix
    cmake_prefix_paths << Formula["vulkan-headers"].prefix
    cmake_prefix_paths << Formula["vtk@9.5.2_py313"].prefix
    cmake_prefix_paths << Formula["xerces-c"].prefix
    cmake_prefix_paths << Formula["xz"].prefix
    cmake_prefix_paths << Formula["yaml-cpp"].prefix
    cmake_prefix_paths << Formula["zlib-ng-compat"].prefix

    if OS.linux?
      cmake_prefix_paths << Formula["fontconfig"].prefix
      cmake_prefix_paths << Formula["libglvnd"].prefix
      cmake_prefix_paths << Formula["libx11"].prefix
      cmake_prefix_paths << Formula["libxcb"].prefix
      cmake_prefix_paths << Formula["llvm"].prefix
      cmake_prefix_paths << Formula["mesa"].prefix
      cmake_prefix_paths << Formula["mesa-glu"].prefix
      cmake_prefix_paths << Formula["openblas"].prefix
      cmake_prefix_paths << Formula["open-mpi"].prefix
    end

    cmake_prefix_path_string = cmake_prefix_paths.join(";")

    # Check if Xcode.app exists
    if File.directory?("/Applications/Xcode.app")
      apl_sdk = "/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
      apl_frmwks ="#{apl_sdk}/System/Library/Frameworks"
      cmake_ar = "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/ar"
      cmake_ld = "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/ld"

    else
      apl_sdk = "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"
      apl_frmwks = "#{apl_sdk}/System/Library/Frameworks"
      cmake_ar = "/Library/Developer/CommandLineTools/usr/bin/ar"
      cmake_ld = "/Library/Developer/CommandLineTools/usr/bin/ld"
    end

    # TODO: stub out the below cmake vars
    # -DCMAKE_OSX_SYSROOT=#{cmake_osx_sysroot}
    # -DCMAKE_CXX_FLAGS="-fuse-ld=lld"
    # -DBUILD_ENABLE_CXX_STD=C++17
    # -DCMAKE_INSTALL_RPATH=#{prefix}/lib
    # -DCMAKE_INSTALL_RPATH=#{rpath}
    # -DBUILD_DRAWING=1
    # -DBUILD_SMESH=1
    # -DFREECAD_USE_QTWEBMODULE=#{qtwebmodule}
    # -DCMAKE_EXE_LINKER_FLAGS="-v"

    if OS.mac?
      arch = Hardware::CPU.arch.to_s
      fver = OS::Mac.full_version.to_s

      args_macos_only = %W[
        -DCMAKE_OSX_ARCHITECTURES=#{arch}
        -DCMAKE_OSX_DEPLOYMENT_TARGET=#{fver}
        -DCMAKE_AR=#{cmake_ar}
        -DCMAKE_LINKER=#{cmake_ld}
        -DCMAKE_INSTALL_NAME_TOOL:FILEPATH=/usr/bin/install_name_tool
        -DOPENGL_INCLUDE_DIR=#{apl_frmwks}/OpenGL.framework
        -DOPENGL_gl_LIBRARY=#{apl_frmwks}/OpenGL.framework
        -DOPENGL_GLU_INCLUDE_DIR=#{apl_frmwks}/OpenGL.framework
        -DOPENGL_glu_LIBRARY=#{apl_frmwks}/OpenGL.framework
        -DCOREFOUNDATION_LIBRARY=#{apl_frmwks}/CoreFoundation.framework
        -DCMAKE_IGNORE_PATH=#{hbp}/Cellar/qt@5;#{hbp}/opt/qt@5;

        -DNetgen_DIR=#{formula_opt_prefix("netgen@6.2.2601")}/Contents/Resources/CMake
      ]
    end
    # -DCMAKE_IGNORE_PATH=#{hbp}/lib;#{hbp}/include/QtCore;#{hbp}/Cellar/qt;
    # -D_Qt5UiTools_RELEASE_AppKit_PATH=#{apl_frmwks}/AppKit.framework
    # -D_Qt5UiTools_RELEASE_Metal_PATH=#{apl_frmwks}/Metal.framework
    # -D_Qt5UiTools_RELEASE_DiskArbitration_PATH=#{apl_frmwks}/DiskArbitration.framework
    # -D_Qt5UiTools_RELEASE_IOKit_PATH=#{apl_frmwks}/IOKit.framework
    # -D_Qt5UiTools_RELEASE_OpenGL_PATH=#{apl_frmwks}/OpenGL.framework
    # -D_Qt5UiTools_RELEASE_AGL_PATH=#{apl_frmwks}/AGL.framework

    if OS.linux?
      clang_cc = formula_opt_bin("llvm")/"clang"
      clang_cxx = formula_opt_bin("llvm")/"clang++"
      clang_ld = formula_opt_bin("lld")/"lld"
      clang_ar = formula_opt_bin("llvm")/"llvm-ar"

      openglu_inc_dir = formula_opt_include("mesa-glu")

      puts "----------------------------------------------------"
      puts openglu_inc_dir
      puts "----------------------------------------------------"

      # NOTE: ipatch, linker req because, https://github.com/FreeCAD/homebrew-freecad/issues/546
      linux_linker_flags = "-L#{HOMEBREW_PREFIX}/opt/gcc/lib/gcc/current " \
                           "-Wl,-rpath,#{HOMEBREW_PREFIX}/opt/gcc/lib/gcc/current"

      # NOTE: keg-only and versioned (@) runtime deps may not be linked into #{hbp}/lib,
      # ie. icu4c@79 is not keg-only on linux but can be left unlinked when another icu4c@ is linked
      # ... thus causing rpath issues on *nix based systems
      unlinked_dep_libs = deps.reject(&:build?)
                              .map(&:to_formula)
                              .select { |f| f.keg_only? || f.versioned_formula? }
                              .map(&:opt_lib)
                              .select(&:directory?)

      # NOTE: hbp/lib must be last, linked core formulae can share a soname with
      # our versioned deps but have a different ABI, ie. coin3d 4.0.10 vs
      # coin3d@4.0.8_py313_qt6 (both libCoin.so.80)
      install_rpath = [*unlinked_dep_libs, hbp/"lib"].join(";")

      args_linux_only = %W[
        -DX11_X11_INCLUDE_PATH=#{hbp}/opt/libx11/include/X11
        -DCMAKE_C_COMPILER=#{clang_cc}
        -DCMAKE_CXX_COMPILER=#{clang_cxx}
        -DCMAKE_LINKER=#{clang_ld}
        -DCMAKE_AR=#{clang_ar}
        -DOPENGL_GLU_INCLUDE_DIR=#{openglu_inc_dir}
        -DCMAKE_EXE_LINKER_FLAGS=#{linux_linker_flags}

        -DCMAKE_INSTALL_RPATH=#{install_rpath}
      ]
    end

    ninja_bin = formula_opt_bin("ninja")/"ninja"

    # NOTE: building with PCL enabled, recent versions of pcl have updated to "imported targets"
    ENV.append "CXXFLAGS", "-isystem #{Formula["flann"].include}"

    args = %W[
      -DHOMEBREW_PREFIX=#{hbp}
      -DCMAKE_PREFIX_PATH=#{cmake_prefix_path_string}
      -DCMAKE_INSTALL_PREFIX=#{prefix}
      -DCMAKE_VERBOSE_MAKEFILE=1
      -DCMAKE_BUILD_TYPE=RelWithDebInfo

      -GNinja
      -DCMAKE_MAKE_PROGRAM=#{ninja_bin}

      -DPython_EXECUTABLE=#{ENV["PYTHON"]}
      -DPython_INCLUDE_DIRS=#{py_inc_dir}
      -DPython_LIBRARIES=#{py_lib_path}

      -DPython3_EXECUTABLE=#{ENV["PYTHON"]}
      -DPython3_INCLUDE_DIRS=#{py_inc_dir}
      -DPython3_LIBRARIES=#{py_lib_path}

      -DFREECAD_QT_VERSION=6
      -DFREECAD_USE_PYBIND11=1
      -DFREECAD_USE_EXTERNAL_KDL=1
      -DBUILD_FEM_NETGEN=1
      -DFREECAD_USE_PCL=1

      -DCMAKE_FIND_USE_SYSTEM_ENVIRONMENT_PATH=FALSE
      -DCMAKE_FIND_USE_CMAKE_SYSTEM_PATH=FALSE

      -L
    ]

    # TODO: probably require a seperate formula to post_install the freecad py module
    args << "-DINSTALL_TO_SITEPACKAGES=OFF"

    # NOTE: useful cmake debugging args
    # --trace
    # -L

    ENV.remove "PATH", formula_opt_prefix("coin3d")/"bin"
    ENV.remove "PATH", formula_opt_prefix("pyside@2")/"bin"
    # ENV.remove "PATH", Formula["pyqt"].opt_prefix/"bin"

    ENV.remove "PKG_CONFIG_PATH", formula_opt_prefix("coin3d")/"lib/pkgconfig"
    ENV.remove "PKG_CONFIG_PATH", formula_opt_prefix("pyside@2")/"lib/pkgconfig"
    ENV.remove "PKG_CONFIG_PATH", formula_opt_prefix("qt@5")/"lib/pkgconfig"
    # ENV.remove "PKG_CONFIG_PATH", Formula["qt"].opt_prefix/"lib/pkgconfig"

    ENV.remove "CMAKE_FRAMEWORK_PATH", formula_opt_prefix("coin3d")/"Frameworks"
    ENV.remove "CMAKE_FRAMEWORK_PATH", formula_opt_prefix("qt@5")/"Frameworks"

    ENV.remove "HOMEBREW_INCLUDE_PATHS", formula_opt_prefix("coin3d")/"include"
    ENV.remove "HOMEBREW_LIBRARY_PATHS", formula_opt_prefix("coin3d")/"lib"
    ENV.remove "HOMEBREW_INCLUDE_PATHS", formula_opt_prefix("qt@5")/"include"
    ENV.remove "HOMEBREW_LIBRARY_PATHS", formula_opt_prefix("qt@5")/"lib"

    # NOTE: ipatch, building rc2 >= tags of freecad require resource blocks due to the use of git submodules
    # NOTE: resources have to be in the correct buildpath
    resource("googletest").stage(buildpath/"tests/lib")
    resource("msgsl").stage(buildpath/"src/3rdParty/GSL")
    resource("ondselsolver").stage(buildpath/"src/3rdParty/OndselSolver")

    args.concat(args_macos_only) if OS.mac?
    args.concat(args_linux_only) if OS.linux?

    # populate version info lost from tarball ie. because not .git dir
    # NOTE: ipatch, run the below 2 cmds in the git clone of the fc src dir
    # 1. `git rev-parse --short 1.0.2` wcref
    # 2. `git log -1 --format=%ci 1.0.2` wcdate
    inreplace buildpath/"src/Build/Version.h.cmake" do |s|
      s.gsub! "${PACKAGE_WCREF}", "256fc7eff3"
      s.gsub! "${PACKAGE_WCDATE}", "2025-08-05T17:19:07-03:00"
      s.gsub! "${PACKAGE_WCURL}", "https://github.com/FreeCAD/FreeCAD"
    end

    # NOTE: recent pyside v6.{11,12}.x versions changed headers around
    # PySide6 moved PySide::PyObjectWrapper out of signalmanager.h into pyobjectwrapper.h
    inreplace "src/Gui/PythonWrapper.cpp",
      "# include <signalmanager.h>",
      "# include <signalmanager.h>\n# if __has_include(<pyobjectwrapper.h>)\n#  include <pyobjectwrapper.h>\n# endif"

    # Newer Qt 6 headers only forward-declare QFileInfo here, so include it explicitly
    inreplace "src/Mod/Start/Gui/FileCardDelegate.cpp",
      '#include "FileCardDelegate.h"',
      "#include <QFileInfo>\n#include \"FileCardDelegate.h\""

    inreplace "src/Mod/TechDraw/Gui/SymbolChooser.cpp",
          '#include "SymbolChooser.h"',
          "#include <QDir>\n#include <QFileInfo>\n#include \"SymbolChooser.h\""

    # NOTE: avoid in source builds
    puts "current working directory: #{Dir.pwd}"
    build_dir = buildpath/"build"
    # Create the build directory if it doesn't exist
    mkdir_p(build_dir)
    # Change the working directory to the build directory
    cd build_dir do
      puts "----------------------------------------------------"
      puts Dir.pwd
      puts "Buildpath is: #{buildpath}"
      puts "----------------------------------------------------"

      system "cmake", *args, buildpath.to_s
      system "cmake", "--build", "."
      system "cmake", "--install", "."
    end
  end

  post_install_steps do
    on_macos do
      symlink "MacOS/FreeCAD", "bin/freecad",
              source_base: :prefix, target_base: :homebrew_prefix, overwrite: true
      symlink "MacOS/FreeCADCmd", "bin/freecadcmd",
              source_base: :prefix, target_base: :homebrew_prefix, overwrite: true
    end

    on_linux do
      symlink "FreeCAD", "bin/freecad",
              source_base: :bin, target_base: :homebrew_prefix, overwrite: true
      symlink "FreeCADCmd", "bin/freecadcmd",
              source_base: :bin, target_base: :homebrew_prefix, overwrite: true
    end
  end

  def caveats
    <<-EOS
    After installing FreeCAD you may want to do the following:

    1. Due to recent code signing updates with Catalina and newer
       building a FreeCAD.app bundle using the existing python
       script no longer works due to updating the rpaths of the
       copied executables and libraries into a FreeCAD.app
       bundle, unless performing a work around described in the
       below github issue comment,
       https://github.com/FreeCAD/homebrew-freecad/issues/348#issuecomment-1248927545

    2. presently the freecad py module is NOT globally accessible, ie.
       one cannot directly run `import freecad` from a python v#{PY_VER}
       repl
    EOS
  end

  test do
    # NOTE: make test more robust and accurate
    system "true"
  end
end
