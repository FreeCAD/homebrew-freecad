# SPDX-License-Identifier: LGPL-2.1-or-later
# SPDX-FileNotice: Part of the FreeCAD project.

class FreecadAT263Py313Qt6 < Formula
  desc "Parametric 3D modeler"
  homepage "https://freecad.org/"
  license "GPL-2.0-only"
  revision 1

  stable do
    url "https://github.com/FreeCAD/FreeCAD/archive/refs/tags/26.3.tar.gz"
    sha256 "0c48c685dad9c9ef61c7a310ff896acb35f6d58850a310ba1a90a06ac7489f68"

    # NOTE: ipatch, ie. local patch `url "file:///#{HOMEBREW_PREFIX}/Library/Taps/freecad/homebrew-freecad/patches/`
    # run `brew cleanup` when editing local patch files on each subsequent `brew install`
    #---
    resource "addonmanager" do
      url "https://github.com/freecad/addonmanager/archive/937b6877239dc78ef59eeefe8099e5f14243eda1.tar.gz"
      sha256 "70b2fa7f3c58c0ea5be830de90d33369670ee6658f13aeb7684f1ea478528178"
    end

    resource "coin" do
      url "https://github.com/FreeCAD/coin/archive/dc05ca0469f2b3b10ea4a93b468d95b5a5374bac.tar.gz"
      sha256 "8918a86b4548feda0fddcb44d676cc8bf23091505043cd71cfdcf37afc27714e"
    end

    resource "msgsl" do
      url "https://github.com/microsoft/GSL/archive/refs/tags/v4.1.0.tar.gz"
      sha256 "0a227fc9c8e0bf25115f401b9a46c2a68cd28f299d24ab195284eb3f1d7794bd"
    end

    resource "pivy" do
      url "https://github.com/FreeCAD/pivy/archive/515f038d32f163a976acd8a8cd9e8d26e1d0b884.tar.gz"
      sha256 "9a7169062451a69a24748f70e2a1a0b729260b7640630b40b77893a0af20e9b8"
    end

    # NOTE: ipatch, building rc2 >= tags of freecad require resource blocks due to the use of git submodules
    resource "ondselsolver" do
      url "https://github.com/FreeCAD/OndselSolver/archive/4be80eef02a3486cda0d78f3ccbb308d207a9639.tar.gz"
      sha256 "701a5b6814114d3bd358700b4308e0c75c8fe86d24400d5accde0f3c11e3580a"
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/freecad/freecad"
    manifest_sha256 "8b0bba08539f953d1f2c475a20832f008118f986236556f9a4b4b7e03ee2ef3a"
    sha256 cellar: :any, arm64_tahoe:   "de0c94d34ccb8195692a22d94189ac5036901b77572dcdc7fd1c4648156fea8b"
    sha256 cellar: :any, arm64_sequoia: "f1ae433d93ab9980761069ddee07071c24fee4f142ff1e6353b97247457bae76"
    sha256               arm64_linux:   "3accbb71f79f91a8989ab9cc4700f974c5282194273137a485fea3101e6cac34"
    sha256               x86_64_linux:  "70a2a375fe3eae56f967db9c1a2ede5f61add359f2f601ae8f5031491258d54f"
  end

  # populate version info lost from tarball ie. because not .git dir
  # NOTE: run the below 2 cmds in the git clone of the fc src dir
  # 1. `git rev-parse --short 1.1.3` wcref
  # 2. `git log -1 --format=%ci 1.1.3` wcdate
  PY_VER = "3.13".freeze
  VERSION_COMMIT_REF = "bdfd04f951".freeze
  VERSION_COMMIT_DATE = "2026-12-03 16:07:02 +0100".freeze

  head do
    url "https://github.com/freecad/FreeCAD.git", branch: "main", shallow: false

    patch do
      url "https://raw.githubusercontent.com/FreeCAD/homebrew-freecad/1fde4f693950d77e8617c08921d50c1aba3f0a56/patches/freecad-0.20.2-cmake-find-xercesc.patch"
      sha256 "adb30f5d723672d1d54db4a236bce8a85e9bc9d0667ef88a7360e4cae1bb27c9"
    end
  end

  keg_only :versioned_formula

  depends_on "cmake" => :build
  depends_on "gcc" => :build # gfortran req for FEM WB
  depends_on "lld" => :build if OS.linux?
  depends_on "ninja" => :build
  depends_on "pkg-config" => :build
  depends_on "swig" => :build
  depends_on "boost"
  depends_on "cups" # qt6
  depends_on "cython"
  depends_on "doxygen"
  depends_on "expat"
  depends_on "flann"
  depends_on "fmt"
  depends_on "fontconfig" if OS.linux?
  depends_on "freecad/freecad/calculix@2.23"
  depends_on "freecad/freecad/fc_bundle_py313_qt6"
  depends_on "freecad/freecad/med-file@5.0.0_py313"
  depends_on "freecad/freecad/netgen@6.2.2601" # uses py313
  depends_on "freecad/freecad/pyside6_py313"
  depends_on "freecad/freecad/vtk@9.5.2_py313"
  depends_on "freeimage"
  depends_on "freetype"
  depends_on "glew"
  depends_on "googletest"
  depends_on "harfbuzz"
  depends_on "hdf5"
  depends_on "icu4c@79" # because macos-15 bld err
  depends_on "libaec"
  depends_on "libomp"
  depends_on "libx11" if OS.linux?
  depends_on "llvm" if OS.linux?
  depends_on "mesa" if OS.linux?
  depends_on "mesa-glu" if OS.linux?
  depends_on "nlohmann-json"
  depends_on "numpy"
  depends_on "open-mpi" if OS.linux?
  depends_on "openblas" if OS.linux?
  depends_on "opencascade"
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

    # NOTE: apple's clang & clang++ do not provide batteries for open-mpi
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
    ENV.remove "PATH", formula_opt_prefix("coin3d@4.0.8_py313_qt6")/"bin"
    puts "PATH=#{ENV["PATH"]}"

    cmake_prefix_paths = []
    # cmake_prefix_paths << Formula["llvm"].prefix
    cmake_prefix_paths << Formula["boost"].prefix
    cmake_prefix_paths << Formula["calculix@2.23"].prefix
    cmake_prefix_paths << Formula["cups"].prefix
    cmake_prefix_paths << Formula["double-conversion"].prefix
    cmake_prefix_paths << Formula["doxygen"].prefix
    cmake_prefix_paths << Formula["eigen"].prefix
    cmake_prefix_paths << Formula["expat"].prefix
    cmake_prefix_paths << Formula["flann"].prefix
    cmake_prefix_paths << Formula["fmt"].prefix
    cmake_prefix_paths << Formula["freeimage"].prefix
    cmake_prefix_paths << Formula["freetype"].prefix
    cmake_prefix_paths << Formula["glew"].prefix
    cmake_prefix_paths << Formula["googletest"].prefix
    cmake_prefix_paths << Formula["harfbuzz"].prefix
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
    cmake_prefix_paths << Formula["opencascade"].prefix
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

    # NOTE: the below cmake vars can be stubbed out ie. set
    # -DCMAKE_OSX_SYSROOT=#{cmake_osx_sysroot}
    # -DCMAKE_CXX_FLAGS="-fuse-ld=lld"
    # -DCMAKE_INSTALL_RPATH=#{prefix}/lib
    # -DCMAKE_INSTALL_RPATH=#{rpath}
    # -DBUILD_DRAWING=1
    # -DBUILD_SMESH=1
    # -DFREECAD_USE_QTWEBMODULE=#{qtwebmodule}
    # -DCMAKE_EXE_LINKER_FLAGS="-v"
    # -DCCACHE_PROGRAM:FILEPATH=CCACHE_PROGRAM-NOTFOUND
    # -DFREECAD_PARALLEL_COMPILE_JOBS:BOOL=OFF
    # -DFREECAD_PARALLEL_LINK_JOBS:BOOL=OFF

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
                           "-Wl,-rpath,#{HOMEBREW_PREFIX}/opt/gcc/lib/gcc/current " \
                           "-L#{formula_opt_lib("tbb")} -ltbb " \
                           "-fuse-ld=lld"

      # NOTE: keg-only and versioned (@) runtime deps may not be linked into #{hbp}/lib,
      # ie. icu4c@79 is not keg-only on linux but can be left unlinked when another icu4c@ is linked
      # ... thus causing rpath issues on *nix based systems
      unlinked_dep_libs = deps.reject(&:build?)
                              .map(&:to_formula)
                              .select { |f| f.keg_only? || f.versioned_formula? }
                              .map(&:opt_lib)
                              .select(&:directory?)

      install_rpath = [hbp/"lib", *unlinked_dep_libs].join(";")

      args_linux_only = %W[
        -DX11_X11_INCLUDE_PATH=#{hbp}/opt/libx11/include/X11
        -DCMAKE_C_COMPILER=#{clang_cc}
        -DCMAKE_CXX_COMPILER=#{clang_cxx}
        -DCMAKE_LINKER=#{clang_ld}
        -DCMAKE_AR=#{clang_ar}
        -DOPENGL_GLU_INCLUDE_DIR=#{openglu_inc_dir}
        -DCMAKE_EXE_LINKER_FLAGS=#{linux_linker_flags}
        -DCMAKE_SHARED_LINKER_FLAGS=-fuse-ld=lld
        -DCMAKE_MODULE_LINKER_FLAGS=-fuse-ld=lld
        -DCMAKE_INSTALL_RPATH=#{install_rpath}
        -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON
      ]
    end

    ninja_bin = formula_opt_bin("ninja")/"ninja"

    # NOTE: tbb circa aug 2026 is giving missing header error ie. blocked_range.h
    ENV.append "CFLAGS", "-isystem #{Formula["tbb"].include}"

    # bld err w/ 1.1.3 tarball due to SoFCOffscreenRenderer.cpp
    ENV.append "CXXFLAGS", "-isystem #{Formula["mesa-glu"].include}"

    ENV.append "CXXFLAGS", "-isystem #{Formula["mesa"].include}"

    # NOTE: when build with PCL enabled recent versions of pcl have updated to "imported targets"
    ENV.append "CXXFLAGS", "-isystem #{Formula["flann"].include}"

    ENV.append "CXXFLAGS", "-isystem #{Formula["med-file"].include}"
    ENV.append "CXXFLAGS", "-isystem #{Formula["pybind11"].include}"

    args = %W[
      -DHOMEBREW_PREFIX=#{hbp}
      -DCMAKE_PREFIX_PATH=#{cmake_prefix_path_string}
      -DCMAKE_INSTALL_PREFIX=#{prefix}
      -DCMAKE_VERBOSE_MAKEFILE:BOOL=ON
      -DCMAKE_BUILD_TYPE=RelWithDebInfo

      -DBUILD_ENABLE_CXX_STD=23

      -GNinja
      -DCMAKE_MAKE_PROGRAM=#{ninja_bin}

      -DPython_EXECUTABLE=#{ENV["PYTHON"]}
      -DPython_INCLUDE_DIRS=#{py_inc_dir}
      -DPython_LIBRARIES=#{py_lib_path}

      -DPython3_EXECUTABLE=#{ENV["PYTHON"]}
      -DPython3_INCLUDE_DIRS=#{py_inc_dir}
      -DPython3_LIBRARIES=#{py_lib_path}

      -DFREECAD_QT_VERSION=6
      -DFREECAD_USE_PYBIND11:BOOL=ON
      -DFREECAD_USE_EXTERNAL_KDL:BOOL=ON
      -DBUILD_FEM_NETGEN:BOOL=ON
      -DFREECAD_LIBPACK_USE:BOOL=OFF
      -DBUILD_WITH_CONDA:BOOL=OFF

      -DFREECAD_USE_PCL:BOOL=ON
      -DVTK_DIR=#{formula_opt_lib("freecad/freecad/vtk@9.5.2_py313")}/cmake/vtk-9.5

      -DCMAKE_FIND_USE_SYSTEM_ENVIRONMENT_PATH=FALSE
      -DCMAKE_FIND_USE_CMAKE_SYSTEM_PATH=FALSE

      -DCMAKE_IGNORE_PATH=#{hbp}/Cellar/qt@5;#{hbp}/opt/qt@5;/lib64;/usr/lib64;

      -DFREECAD_USE_EXTERNAL_COIN_PIVY:BOOL=OFF
      -L
    ]

    # NOTE: ipatch, the below vars were required to get cmake to configure freecad on ubuntu 22.04
    if OS.linux? && File.exist?("/etc/os-release") &&
       File.read("/etc/os-release").include?('VERSION_ID="22.04"')
      qt_module_prefixes = %w[qtsvg qttools qtbase].map { |f| formula_opt_prefix(f) }
      args << "-DQT_ADDITIONAL_PACKAGES_PREFIX_PATH=#{qt_module_prefixes.join(";")}"
    end

    # TODO: probably requires a separate formula to post_install the freecad py module
    # ...or some sort of post install step
    args << "-DINSTALL_TO_SITEPACKAGES=OFF"

    # NOTE: useful cmake debugging args
    # --trace
    # -L

    ENV.remove "PKG_CONFIG_PATH", formula_opt_prefix("qt@5")/"lib/pkgconfig"

    ENV.remove "CMAKE_FRAMEWORK_PATH", formula_opt_prefix("qt@5")/"Frameworks"

    ENV.remove "HOMEBREW_INCLUDE_PATHS", formula_opt_prefix("qt@5")/"include"
    ENV.remove "HOMEBREW_INCLUDE_PATHS", formula_opt_prefix("coin3d@4.0.8_py313_qt6")/"include"
    ENV.remove "HOMEBREW_LIBRARY_PATHS", formula_opt_prefix("qt@5")/"lib"
    ENV.remove "HOMEBREW_LIBRARY_PATHS", formula_opt_prefix("coin3d@4.0.8_py313_qt6")/"lib"

    # NOTE: resources have to be in the correct buildpath
    resource("addonmanager").stage(buildpath/"src/Mod/AddonManager")
    resource("coin").stage(buildpath/"src/3rdParty/coin")
    resource("msgsl").stage(buildpath/"src/3rdParty/GSL")
    resource("ondselsolver").stage(buildpath/"src/3rdParty/OndselSolver")
    resource("pivy").stage(buildpath/"src/3rdParty/pivy")

    args.concat(args_macos_only) if OS.mac?
    args.concat(args_linux_only) if OS.linux?

    inreplace buildpath/"src/Build/Version.h.cmake" do |s|
      s.gsub!(/^(#define FCRevision\s+").*(".*$)/, "\\1#{VERSION_COMMIT_REF}\\2")
      s.gsub!(/^(#define FCRevisionDate\s+").*(".*$)/, "\\1#{VERSION_COMMIT_DATE}\\2")
      s.gsub!(/^(#define FCRepositoryURL\s+").*(".*$)/, "\\1https://github.com/FreeCAD/FreeCAD\\2")
    end

    # NOTE: recent pyside v6.{11,12}.x versions changed headers around
    # PySide6 moved PySide::PyObjectWrapper out of signalmanager.h into pyobjectwrapper.h
    inreplace "src/Gui/PythonWrapper.cpp",
      "# include <signalmanager.h>",
      "# include <signalmanager.h>\n# if __has_include(<pyobjectwrapper.h>)\n#  include <pyobjectwrapper.h>\n# endif"

    inreplace buildpath/"src/Mod/Import/App/dxf/ImpExpDxf.h",
            "        // The raw geometric shape.\n        " \
            "TopoDS_Shape shape;",
            "        // The raw geometric shape.\n        " \
            "TopoDS_Shape shape;\n\n        " \
            "GeometryBuilder() = default;\n        " \
            "explicit GeometryBuilder(const TopoDS_Shape& s, " \
            "PrimitiveType t = PrimitiveType::None) : shape(s), type(t) {}"

    inreplace buildpath/"src/Mod/Import/App/dxf/ImpExpDxf.h",
            "GeometryBuilder(shape)",
            "GeometryBuilder{shape}"

    # NOTE: AppleClang versions don't map to upstream LLVM; AppleClang 17 ~= LLVM 19 and handles C++23
    inreplace buildpath/"cMake/FreeCAD_Helpers/CompilerChecksAndSetups.cmake",
      "elseif(CMAKE_COMPILER_IS_CLANGXX AND CMAKE_CXX_COMPILER_VERSION VERSION_LESS 18.0)",
      "elseif(CMAKE_COMPILER_IS_CLANGXX AND NOT CMAKE_CXX_COMPILER_ID STREQUAL \"AppleClang\" " \
      "AND CMAKE_CXX_COMPILER_VERSION VERSION_LESS 18.0)"

    # debug, verify fix applied
    puts "----------------------------------------------------"
    if File.read(buildpath/"src/Gui/StyleParameters/ParameterManager.h").include?("decltype(_defaultValue_)")
      puts "CTAD decltype fix: APPLIED"
    else
      puts "CTAD decltype fix: FAILED TO APPLY"
    end
    puts "----------------------------------------------------"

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
      if_path_exists "MacOS/PySide", base: :prefix do
        move "MacOS/PySide", "Ext/PySide", source_base: :prefix, target_base: :prefix
      end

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

    3. if multiple versions of freecad are installed then the post install
       step may fail, thus manual linking may be required to put this
       version of freecad in #{HOMEBREW_PREFIX}/bin

    4. (linux) if the mouse cursor is tiny inside FreeCAD, the cursor theme
       is probably not being found. check `xrdb -query | grep -i xcursor`;
       an empty Xcursor.theme means libxcb-cursor looks for a "default" theme
       that homebrew's search path does not include. either set a theme
       (ie. Xcursor.theme: Adwaita, or via xfsettingsd / your DE), or launch with
       XCURSOR_PATH=$HOME/.icons:#{HOMEBREW_PREFIX}/share/icons:/usr/share/icons

       See the following github issue more info on this topic.
       https://github.com/FreeCAD/homebrew-freecad/issues/670

    5. the following addtional env vars are set during the test run ie.
       LANG, LC_ALL, PYTHONIOENCODING, PYTHONUTF8,
       running the test suite because of the following issue,
       https://github.com/FreeCAD/homebrew-freecad/issues/911#issuecomment-7608411081
    EOS
  end

  test do
    env = {
      "FREECAD_USER_HOME" => testpath.to_s,
      "LANG"              => "en_US.UTF-8",
      "LC_ALL"            => "en_US.UTF-8",
      "PYTHONIOENCODING"  => "utf-8",
      "PYTHONUTF8"        => "1",
    }

    if OS.mac?
      freecadcmd = prefix/"MacOS/FreeCADCmd"
      # FreeCAD's App::ApplicationDirectories::configurePaths() calls
      # create_directories() on NSHomeDirectory()-derived paths during
      # initConfig(). NSHomeDirectory() resolves via getpwuid(), so neither
      # $HOME nor FREECAD_USER_HOME/_USER_DATA/_USER_TEMP redirect it, and a
      # filesystem_error there escapes to main() -- FreeCAD then reports only
      # "Unknown runtime error occurred while initializing FreeCAD".
      #
      # Homebrew sandboxes build, test and postinstall on macOS, so those
      # directories cannot be created from this formula. CI pre-creates them
      # (see the "Pre-create FreeCAD state dirs" step in tests.yml).
      # Running `brew test` locally on a machine that has never run FreeCAD
      # will fail until upstream stops treating that failure as fatal.
      # TODO: file an upstream issue, and possibly a PR that fixes the issue.
      env["TMPDIR"] = testpath.to_s
    else
      freecadcmd = bin/"FreeCADCmd"
      env["FREECAD_USER_DATA"] = testpath.to_s
      env["FREECAD_USER_TEMP"] = testpath.to_s
    end

    with_env(env) do
      system freecadcmd, "-t", "0"
    end
  end
end
