# SPDX-License-Identifier: LGPL-2.1-or-later
# SPDX-FileNotice: Part of the FreeCAD project.

class Pyside6Py313 < Formula
  include Language::Python::Virtualenv

  desc "Official Python bindings for Qt"
  homepage "https://wiki.qt.io/Qt_for_Python"
  url "https://download.qt.io/official_releases/QtForPython/pyside6/PySide6-6.12.1-src/pyside-setup-everywhere-src-6.12.1.tar.xz"
  mirror "https://cdimage.debian.org/mirror/qt.io/qtproject/official_releases/QtForPython/pyside6/PySide6-6.12.1-src/pyside-setup-everywhere-src-6.12.1.tar.xz"
  sha256 "0aa1cc6fccad1a3d326c01a793597d2c7cc9c81a9da2c2dd37e5d0bab04f2300"
  # NOTE: We omit some licenses even though they are in SPDX-License-Identifier or LICENSES/ directory:
  # 1. LicenseRef-Qt-Commercial is removed from "OR" options as non-free
  # 2. GFDL-1.3-no-invariants-only is only used by not installed docs, e.g. sources/{pyside6,shiboken6}/doc
  # 3. BSD-3-Clause is only used by not installed examples, tutorials and build scripts
  # 4. Apache-2.0 is only used by not installed examples
  license all_of: [
    { "GPL-3.0-only" => { with: "Qt-GPL-exception-1.0" } },
    { any_of: ["LGPL-3.0-only", "GPL-2.0-only", "GPL-3.0-only"] },
  ]

  livecheck do
    url "https://download.qt.io/official_releases/QtForPython/pyside6/"
    regex(%r{href=.*?PySide6[._-]v?(\d+(?:\.\d+)+)-src/}i)
  end

  bottle do
    root_url "https://ghcr.io/v2/freecad/freecad"
    manifest_sha256 "dbfc317fe5246661adddc21e56ff8b874607da2d7960d60d083721834f890599"
    sha256 cellar: :any, arm64_tahoe:   "b3a33789be378be4c049b35aa7c9cb147a17b6f6598cf9d5927edc81680f7605"
    sha256 cellar: :any, arm64_sequoia: "78d389ca2b14a718d412b115cc9850932ad640ad0a216f47ab245834f2c50d04"
    sha256 cellar: :any, arm64_linux:   "a23c80acc2b14eda6b7b7ff860a2d013daff7332102b5ef2466961503f22f93e"
    sha256 cellar: :any, x86_64_linux:  "99b27eca600cb47e29e9eb22045250de1b0cc58dc7ff8acf5837d7838443a040"
  end

  keg_only :versioned_formula

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "python-setuptools" => :build
  depends_on "qtshadertools" => :build
  depends_on xcode: :build
  depends_on "pkgconf" => :test

  depends_on "freecad/freecad/numpy@2.5.4_py313"
  depends_on "llvm"
  depends_on "python@3.13"
  depends_on "qtbase"
  depends_on "qtcanvaspainter"
  depends_on "qtcharts"
  depends_on "qtconnectivity"
  depends_on "qtdatavis3d"
  depends_on "qtdeclarative"
  depends_on "qtgraphs"
  depends_on "qthttpserver"
  depends_on "qtlocation"
  depends_on "qtmultimedia"
  depends_on "qtnetworkauth"
  depends_on "qtpositioning"
  depends_on "qtquick3d"
  depends_on "qtremoteobjects"
  depends_on "qtscxml"
  depends_on "qtsensors"
  depends_on "qtserialbus"
  depends_on "qtserialport"
  depends_on "qtspeech"
  depends_on "qtsvg"
  depends_on "qttools"
  depends_on "qtwebchannel"
  depends_on "qtwebsockets"
  depends_on "sphinx-doc"

  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  on_macos do
    depends_on "qtshadertools"
  end

  on_sonoma :or_newer do
    depends_on "qtwebengine"
    depends_on "qtwebview"
  end

  on_linux do
    depends_on "gettext" => :test
    depends_on "llvm" # added because ubuntu 22.04 ci runner failed linkage step
    depends_on "mesa" # req for linking against -lintl
    # TODO: Add dependencies on all Linux when `qtwebengine` is bottled on arm64 Linux
    on_intel do
      depends_on "qtwebengine"
      depends_on "qtwebview"
    end
  end

  conflicts_with "pyside",
    because: "both this version and upstream pyside@6 attempt to install py modules into the site-packages dir"

  fails_with gcc: "5"

  def python3
    "python3.13"
  end

  def install
    ENV["CLANG_INSTALL_DIR"] = ENV["LLVM_INSTALL_DIR"] = formula_opt_prefix("llvm")

    ENV.append_path "PYTHONPATH", buildpath/"build/sources"

    if OS.linux?
      # Workaround to search versioned LLVM path before HOMEBREW_PREFIX/lib
      ENV.append "LDFLAGS", "-Wl,-rpath,#{rpath(target: formula_opt_lib("llvm"))}"
      inreplace "sources/shiboken6/cmake/ShibokenHelpers.cmake",
                'list(APPEND path_dirs "${libclang_lib_dir}")',
                'list(PREPEND path_dirs "${libclang_lib_dir}")'
    end

    extra_include_dirs = [formula_opt_include("qt")]
    extra_include_dirs << formula_opt_include("mesa") if OS.linux?
    extra_include_dirs << [formula_opt_include("qttools")]

    # upstream issue: https://bugreports.qt.io/browse/PYSIDE-1684
    inreplace "sources/pyside6/cmake/Macros/PySideModules.cmake",
      "${shiboken_include_dirs}",
      "${shiboken_include_dirs}:#{extra_include_dirs.join(":")}"

    # Install python scripts into pkgshare rather than bin
    inreplace "sources/pyside-tools/CMakeLists.txt", "DESTINATION bin", "DESTINATION #{pkgshare}"
    inreplace "sources/pyside-tools/CMakeLists.txt",
              '"bin/deploy_lib/android"', "\"#{pkgshare}/deploy_lib/android\""
    inreplace "sources/pyside-tools/cmake/PySideToolsHelpers.cmake",
              "DESTINATION bin", "DESTINATION #{pkgshare}"

    # Avoid shim reference
    inreplace "sources/shiboken6_generator/ApiExtractor/CMakeLists.txt", "${CMAKE_CXX_COMPILER}", ENV.cxx

    shiboken6_module = prefix/Language::Python.site_packages(python3)/"shiboken6"

    ENV.prepend_path "CMAKE_PREFIX_PATH", formula_opt_prefix("python@3.13")

    # setup numpy include dir
    numpy_inc_dir = formula_opt_prefix("numpy@2.5.4_py313")/"lib/python3.13/site-packages/numpy/_core/include"

    # Remove Assistant/Designer/Linguist - not provided by the qt formula
    inreplace "sources/pyside-tools/CMakeLists.txt" do |s|
      s.gsub!(/^\s*if ?\(APPLE\).*?endif\(\)\n/m, "")
    end

    puts "-------------------------------------------------"
    puts "PYTHONPATH=#{ENV["PYTHONPATH"]}"
    puts "PATH=#{ENV["PATH"]}"
    puts "PATH Datatype: #{ENV["PATH"].class}"
    puts "CMAKE_PREFIX_PATH=#{ENV["CMAKE_PREFIX_PATH"]}"
    puts "-------------------------------------------------"

    # NOTE: ipatch, it appears Qt6CanvasPainter may have been introduced in qt v6.11
    # ...and causes a build err on asahi linux ie. arm64
    # NOWORK!
    # if OS.linux? && Hardware::CPU.arm?
    #   cmake_args << "-DQt6CanvasPainter_FOUND=FALSE"
    # end

    cmake_args = std_cmake_args

    system "cmake", "-S", ".", "-B", "build",
                     "-DCMAKE_MODULE_LINKER_FLAGS=-Wl,-rpath,#{rpath(source: shiboken6_module)}",
                     "-DCMAKE_INSTALL_RPATH=#{lib}",
                     "-DCMAKE_PREFIX_PATH=#{ENV["CMAKE_PREFIX_PATH"]}",
                     "-DBUILD_TESTS=OFF",
                     "-DBUILD_DOCS=ON",
                     "-DNO_QT_TOOLS=NO",
                     "-DFORCE_LIMITED_API=NO",
                     "-DNUMPY_INCLUDE_DIR=#{numpy_inc_dir}",
                     "-DCMAKE_DISABLE_FIND_PACKAGE_Qt63DCore=TRUE",
                     "-DCMAKE_DISABLE_FIND_PACKAGE_Qt63DRender=TRUE",
                     "-DCMAKE_DISABLE_FIND_PACKAGE_Qt63DInput=TRUE",
                     "-DCMAKE_DISABLE_FIND_PACKAGE_Qt63DLogic=TRUE",
                     "-DCMAKE_DISABLE_FIND_PACKAGE_Qt63DAnimation=TRUE",
                     "-DCMAKE_DISABLE_FIND_PACKAGE_Qt63DExtras=TRUE",
                     "-G Ninja",
                     "-L",
                     *cmake_args

    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Ensure .py helper scripts are installed to `libexec/bin`
    # %w[
    #   requirements-android.txt deploy.py android_deploy.py
    #   qtpy2cpp.py qml.py metaobjectdump.py project.py
    #   qtpy2cpp_lib deploy_lib project_lib
    # ].each { |f| libexec.install bin/f if (bin/f).exist? }

    # Fix shims references in shiboken6
    # inreplace bin/"shiboken6" do |s|
    #   s.gsub! "#{HOMEBREW_LIBRARY}/Homebrew/shims/mac/super/", ""
    # end

    # fix rpath issues on macos with python packages / modules, same fix used in med
    if OS.mac?
      %w[PySide6 shiboken6].each do |pkg|
        Dir[lib/"python3.13/site-packages/#{pkg}/*.so"].each do |f|
          MachO::Tools.add_rpath(f, lib.to_s)
        end
      end
    end
  end

  post_install_steps do
    write_file "python3.13/pyside6.pth",
               "import site; site.addsitedir('{{opt_prefix}}/lib/python3.13/site-packages/')",
               append_newline: true, base: :lib

    symlink "share/PySide6/typesystems", "typesystems",
            source_base: :prefix, target_base: :prefix
    symlink "share/PySide6/glue", "glue",
            source_base: :prefix, target_base: :prefix
    symlink "include/shiboken6", "shiboken6",
            source_base: :prefix, target_base: :prefix
    symlink "include/PySide6", "PySide6",
            source_base: :prefix, target_base: :prefix
  end

  def caveats
    <<-EOS
      1. this a versioned formula designed to work the homebrew-freecad tap
      and differs from the upstream formula by not enabling the
      PY_LIMITED_API on macOS

      2. this formula can not be installed while the upstream
      homebrew-core version of pyside, ie. pyside@6 is linked

      3. if a newer verison pyside is released ie. 6.8 the qt major minor
      version must match, ie. qt 6.7.x can not build pyside 6.8.x

      4. it seems pyside v6.10 changed the install layout directory
      structure, thus the need for additional post install steps.

      5. the arch package is useful for referencing to stay updated
      https://gitlab.archlinux.org/archlinux/packaging/packages/pyside6
    EOS
  end

  test do
    ENV.append_path "PYTHONPATH", lib/"python3.13/site-packages"

    system python3, "-c", "import PySide6"
    system python3, "-c", "import shiboken6"

    modules = %w[
      Core
      Gui
      Network
      Positioning
      Quick
      Svg
      Widgets
      Xml
    ]

    if OS.mac?
      modules << "WebEngineCore" if DevelopmentTools.clang_build_version > 1200
    elsif Hardware::CPU.intel?
      modules << "WebEngineCore"
    end

    modules.each { |mod| system python3, "-c", "import PySide6.Qt#{mod}" }

    pyincludes = shell_output("#{python3}-config --includes").chomp.split
    pylib = shell_output("#{python3}-config --ldflags --embed").chomp.split

    if OS.linux?
      pyver = Language::Python.major_minor_version python3
      pylib += %W[
        -Wl,-rpath,#{formula_opt_lib("python@#{pyver}")}
        -Wl,-rpath,#{lib}
      ]
    end

    (testpath/"test.cpp").write <<~CPP
      #include <shiboken.h>
      int main()
      {
        Py_Initialize();
        Shiboken::AutoDecRef module(Shiboken::Module::import("shiboken6"));
        assert(!module.isNull());
        return 0;
      }
    CPP

    # NOTE: pyside v6.12 changed the path layout for shiboken.h
    # ╰─λ find $bp -name shiboken.h
    # /home/capin/homebrew/Cellar/pyside/6.12.0_1/include/shiboken6/shiboken.h
    # /home/capin/homebrew/Cellar/pyside2@5.15.15_py312/5.15.15_1/include/shiboken2/shiboken.h
    # /home/capin/homebrew/Cellar/pyside6_py313/6.11.1_4/shiboken6/include/shiboken.h
    # /home/capin/homebrew/Cellar/pyside6_py313/6.12.0_5/include/shiboken6/shiboken.h
    shiboken_include = include/"shiboken6"

    shiboken_lib = if OS.mac?
      "shiboken6.cpython-313-darwin"
    elsif Hardware::CPU.arm?
      "shiboken6.cpython-313-aarch64-linux-gnu"
    else
      "shiboken6.cpython-313-x86_64-linux-gnu"
    end

    system ENV.cxx, "-std=c++17", "test.cpp",
                    "-I#{shiboken_include}",
                    "-L#{lib}", "-l#{shiboken_lib}",
                    "-L#{formula_opt_lib("gettext")}",
                    *pyincludes, *pylib, "-o", "test"
    system "./test"
  end
end
