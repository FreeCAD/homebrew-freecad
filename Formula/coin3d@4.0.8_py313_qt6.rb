# SPDX-License-Identifier: LGPL-2.1-or-later
# SPDX-FileNotice: Part of the FreeCAD project.

class Coin3dAT408Py313Qt6 < Formula
  desc "Open Inventor 2.1 API implementation (Coin) with Python bindings (Pivy)"
  homepage "https://coin3d.github.io/"
  license all_of: ["BSD-3-Clause", "ISC"]
  revision 5

  stable do
    url "https://github.com/coin3d/coin/releases/download/v4.0.8/coin-4.0.8-src.tar.gz"
    sha256 "aff6c7edf24cfb935edba46574ec5f83b543c47ff79e40c21fb92dc709b0f2c4"

    # We use the pre-release to support `pyside` and `python@3.12`.
    # This matches Arch Linux[^1] and Debian[^2] packages.
    #
    # [^1]: https://archlinux.org/packages/extra/x86_64/python-pivy/
    # [^2]: https://packages.debian.org/trixie/python3-pivy
    resource "pivy" do
      url "https://github.com/coin3d/pivy/archive/refs/tags/0.6.11.tar.gz"
      sha256 "78f79bd7d1ce7e8140ceba4b1220136ea1f14b4403b1e463c59fa892feed961e"
    end

    resource "soqt" do
      url "https://github.com/coin3d/soqt/releases/download/v1.6.4/soqt-1.6.4-src.tar.gz"
      sha256 "1387d702df5578fdbc16b9c0a12dd52a68c0478f5e112cb6a45c033f02ba4d24"
    end
  end

  livecheck do
    url "https://github.com/coin3d/coin/releases"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/freecad/freecad"
    manifest_sha256 "f06cacd0bb75ad5db4abce42b2e5e6a38cc726824b19c94efae7bc7673297dd8"
    sha256 cellar: :any, arm64_tahoe:   "30f9db3100b0c19e2f0488a3498da39cd0764ad3075d1f4a1548135aa7b1503e"
    sha256 cellar: :any, arm64_sequoia: "0ab73171d1a64449fdf5258c8d98981e5f786cff2909bbcbbf3589920d954b4f"
    sha256 cellar: :any, arm64_linux:   "d001a6e0bf16089d3926e1f7ca85b2a55186e95ef2e53f3ab6b8d01e51307fac"
    sha256 cellar: :any, x86_64_linux:  "e70d5803c37b40c976f174b655291d7fc43243a83f815ef88ccf0510c22d3986"
  end

  head do
    url "https://github.com/coin3d/coin.git", branch: "master"

    resource "pivy" do
      url "https://github.com/coin3d/pivy.git", branch: "master"
    end

    resource "soqt" do
      url "https://github.com/coin3d/soqt.git", branch: "master"
    end
  end

  keg_only :versioned_formula

  depends_on "cmake" => :build
  depends_on "doxygen" => :build
  depends_on "swig" => :build
  depends_on "boost"
  depends_on "freecad/freecad/pyside6_py313"
  depends_on "python-setuptools"
  depends_on "python@3.13"
  depends_on "qt"
  depends_on "qtbase"

  uses_from_macos "expat"

  on_linux do
    depends_on "libglvnd"
    depends_on "libx11"
    depends_on "libxi"
    depends_on "mesa"
    depends_on "mesa-glu"
  end

  def python3
    "python3.13"
  end

  def install
    # NOTE: ipatch, useful links to other distros packaging this software
    # https://packages.altlinux.org/en/sisyphus/srpms/soqt/specfiles/
    # https://gitweb.gentoo.org/repo/gentoo.git/tree/media-libs/coin/coin-4.0.2.ebuild
    # https://gitlab.archlinux.org/archlinux/packaging/packages/soqt/-/blob/main/PKGBUILD
    # https://gitlab.archlinux.org/archlinux/packaging/packages/python-pivy/-/blob/main/PKGBUILD

    # Bundled expat exports XML_* symbols that clash with python's pyexpat on linux

    system "cmake", "-S", ".", "-B", "_build-coin",
                    "-DCMAKE_CXX_STANDARD=11",
                    "-DCOIN_BUILD_DOCUMENTATION=ON",
                    "-DCOIN_BUILD_DOCUMENTATION_MAN=ON",
                    "-DCMAKE_INSTALL_PREFIX=#{prefix}",
                    "-DCMAKE_INSTALL_LIBDIR=lib",
                    "-DUSE_EXTERNAL_EXPAT=ON",
                    "-L"
    puts "----------------------------------------------------"
    puts "CMAKE_PREFIX_PATH=#{ENV["CMAKE_PREFIX_PATH"]}"
    puts "CMAKE_PREFIX_PATH Datatype: #{ENV["CMAKE_PREFIX_PATH"].class}"
    puts "----------------------------------------------------"
    system "cmake", "--build", "_build-coin"
    system "cmake", "--install", "_build-coin"

    resource("soqt").stage do
      system "cmake", "-S", ".", "-B", "_build-soqt",
                      "-DCMAKE_INSTALL_RPATH=#{rpath}",
                      "-DSOQT_BUILD_MAC_FRAMEWORK=OFF",
                      "-DSOQT_BUILD_DOCUMENTATION=ON",
                      "-DSOQT_BUILD_DOC_MAN=ON",
                      "-DSOQT_BUILD_TESTS=OFF",
                      "-DSOQT_USE_QT6:BOOL=ON",
                      "-DCMAKE_PREFIX_PATH=#{prefix}",
                      "-L",
                      *std_cmake_args(find_framework: "FIRST")
      puts "----------------------------------------------------"
      puts "CMAKE_PREFIX_PATH=#{ENV["CMAKE_PREFIX_PATH"]}"
      puts "CMAKE_PREFIX_PATH Datatype: #{ENV["CMAKE_PREFIX_PATH"].class}"
      puts "----------------------------------------------------"

      system "cmake", "--build", "_build-soqt"
      system "cmake", "--install", "_build-soqt"
    end

    # NOTE: ipatch, it seems SOQT is optional dep for pivy thus build soqt first
    resource("pivy").stage do
      # NOTE: swig v4.5.x no longer defines the py2 PyInt_* compat shims,
      # (PyInt_*, PyString_*), and pivy's hand-written typemaps still
      # use them. Apply the same mappings the old swig shim did.
      py2_compat = {
        "PyInt_"              => "PyLong_",
        "PyString_Check"      => "PyBytes_Check",
        "PyString_AsString"   => "PyBytes_AsString",
        "PyString_Size"       => "PyBytes_Size",
        "PyString_FromString" => "PyUnicode_FromString",
      }
      sources = Dir["**/*.{i,h,c,cpp}"]
      py2_compat.each do |before, after|
        files = sources.select { |f| File.read(f).include?(before) }
        inreplace files, before, after unless files.empty?
      end

      # NOTE: this keg must come first, else pivy builds against a linked
      # homebrew-core coin3d. coin >= 4.0.9 changed sizeof(SbString) but kept
      # the libCoin.so.80 soname, which corrupts the heap at runtime
      ENV.prepend_path "CMAKE_PREFIX_PATH", prefix
      ENV.prepend "CPPFLAGS", "-I#{include}"
      ENV.append_path "CMAKE_PREFIX_PATH", formula_opt_prefix("python-setuptools")

      puts "----------------------------------------------------"
      puts "CMAKE_PREFIX_PATH=#{ENV["CMAKE_PREFIX_PATH"]}"
      puts "CMAKE_PREFIX_PATH Datatype: #{ENV["CMAKE_PREFIX_PATH"].class}"
      puts "----------------------------------------------------"

      ENV.append "CXXFLAGS", "-std=c++17"

      qt = Formula["qt"]
      if OS.mac?
        ENV.append "CXXFLAGS", "-F#{qt.opt_lib}"
        qt.opt_lib.glob("Qt*.framework/Headers").each do |dir|
          ENV.append "CXXFLAGS", "-I#{dir}"
        end
      else
        ENV.append "CXXFLAGS", "-I#{qt.opt_include}"
        qt.opt_include.glob("Qt*").each do |dir|
          ENV.append "CXXFLAGS", "-I#{dir}"
        end
      end

      ENV["LDFLAGS"] = "-L#{lib} -Wl,-rpath,#{opt_lib}"

      # NOTE: `--verbose` flag is on by default
      system python3, "-m", "pip", "install", *std_pip_args, "."
    end
  end

  post_install_steps do
    write_file "python3.13/coin3d_py313_qt6-pivy.pth",
      "import site; site.addsitedir('{{opt_prefix}}/lib/python3.13/site-packages/')",
      append_newline: true, base: :lib
  end

  def caveats
    <<~EOS
      this formula is keg-only, and intended to aid in the building of freecad
      this formula should NOT be linked using `brew link` or else errors will
      arise when opening the #{python3} repl
      the test in this formula will fail if a screen (GUI) can not be accessed
    EOS
  end

  test do
    # NOTE: required because formula is keg_only
    coin3d_py313_include = include

    (testpath/"test.cpp").write <<~CPP
      #include <Inventor/SoDB.h>
      int main() {
        SoDB::init();
        SoDB::cleanup();
        return 0;
      }
    CPP

    opengl_flags = if OS.mac?
      ["-Wl,-framework,OpenGL"]
    else
      ["-L#{formula_opt_lib("libglvnd")}", "-lGL"]
    end

    system ENV.cc, "test.cpp", "-L#{lib}", "-lCoin", *opengl_flags, "-o", "test", "-I#{coin3d_py313_include}"
    system "./test"

    ENV.append_path "PYTHONPATH", prefix/Language::Python.site_packages(python3)
    ENV.append_path "PYTHONPATH", formula_opt_prefix("pyside6_py313")/Language::Python.site_packages(python3)
    # Set QT_QPA_PLATFORM to minimal to avoid error:
    # "This application failed to start because no Qt platform plugin could be initialized."
    ENV["QT_QPA_PLATFORM"] = "minimal" if OS.linux? || ENV["HOMEBREW_GITHUB_ACTIONS"]
    system formula_opt_bin("python@3.13")/"python3.13", "-c", <<~EOS
      import shiboken6
      from pivy.sogui import SoGui
      assert SoGui.init("test") is not None
    EOS
    # catches pivy being built against a different coin than it loads
    system formula_opt_bin("python@3.13")/"python3.13", "-c", <<~EOS
      from pivy import coin
      f = coin.SoMFString()
      for i, s in enumerate(["aaa", "bbb", "ccc"]):
          f.set1Value(i, s)
      out = [getattr(f[i], "getString", lambda: f[i])() for i in range(3)]
      assert out == ["aaa", "bbb", "ccc"], out
    EOS
  end
end
