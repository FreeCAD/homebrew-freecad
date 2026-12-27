# SPDX-License-Identifier: LGPL-2.1-or-later
# SPDX-FileNotice: Part of the FreeCAD project.

class NetgenAT622601 < Formula
  desc "C++ Library of NETGEN's tetrahedral mesh generator"
  homepage "https://github.com/ngsolve/netgen"
  url "https://github.com/ngsolve/netgen.git",
    tag:      "v6.2.2601",
    revision: "246352cf45534475117cedacbcb48eb15c21ed6a"
  license "LGPL-2.1-only"
  revision 4
  head "https://github.com/ngsolve/netgen.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:[._]\d+)+(?:p\d+)?)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/freecad/freecad"
    manifest_sha256 "9b7b851ba58039255457e7afa7775690b16618c7f08a526fdf35a3c7580ac088"
    sha256 cellar: :any, arm64_tahoe:   "c15a0bfe4882de86172280dc7fa61ed46f8f6c655ed0a891282aa543a72df7d9"
    sha256 cellar: :any, arm64_sequoia: "036759104bc873eee36e9885e013789c672f9e8e2a1cbfdc488bcb211c062898"
    sha256               arm64_linux:   "4ea30074dd109400af999805b6585a8a4d84d626d1a05c8c215a3560db4e2311"
    sha256               x86_64_linux:  "9fcd8140bd6ac5312eba190a909e5d16ae4856c25d972e077d1aecfcad1fd0df"
  end

  keg_only :versioned_formula

  depends_on "cmake" => :build
  depends_on "llvm" => [:build, :test]
  depends_on "ninja" => :build
  depends_on "freecad/freecad/numpy@2.5.4_py313"
  depends_on "freecad/freecad/opencascade@8.0.2"
  depends_on "python@3.13"
  depends_on "zlib-ng-compat"

  # OCCT 8 compatibility, included upstream in 6.2.2608
  patch do
    url "https://github.com/NGSolve/netgen/commit/e96aa9c121936f040545ff617eb0a6ceaa9c07d2.patch?full_index=1"
    sha256 "6479e628b972b5d5d0a229024a41c399bb30a17c1fa5d513cef70192e12a0fe3"
  end

  def install
    ENV["CC"] = formula_opt_bin("llvm")/"clang"
    ENV["CXX"] = formula_opt_bin("llvm")/"clang++"

    python3 = formula_opt_bin("python@3.13")/"python3.13"

    ENV["PYTHON"] = python3.to_s

    # Get the Python includes directory without duplicates
    py_inc_output = `#{python3}-config --includes`
    py_inc_dirs = py_inc_output.scan(/-I([^\s]+)/).flatten.uniq
    py_inc_dir = py_inc_dirs.join(" ")

    # NOTE: libnglib picked up HOMEBREW_PREFIX/include/pybind11 (pybind11 internals v12)
    # while pyngcore/libngpy used the vendored 3.0.1 (v11) -> separate type registries ->
    # "could not convert default argument 'comm: ngcore::NgMPI_Comm'". Force the vendored
    # headers first; -I in CXXFLAGS is searched before any -I/-isystem CMake adds later.
    ENV.prepend "CXXFLAGS", "-I#{buildpath}/external_dependencies/pybind11/include"

    zlib = formula_opt_prefix("zlib-ng-compat")

    puts "----------------------------------------------------"
    puts "PYTHON=#{ENV["PYTHON"]}"
    puts "----------------------------------------------------"

    args = %W[
      -DCMAKE_INSTALL_PREFIX=#{prefix}
      -DUSE_PYTHON=ON
      -DPython3_EXECUTABLE=#{python3}
      -DPython3_INCLUDE_DIR=#{py_inc_dir}
      -DZLIB_ROOT=#{zlib}
      -DZLIB_INCLUDE_DIR=#{zlib}/include
      -DZLIB_LIBRARY=#{zlib}/lib/#{shared_library("libz")}
      -DUSE_GUI=OFF
      -DUSE_OCC=ON
      -DUSE_SUPERBUILD=OFF
      -DBUILD_FOR_CONDA=OFF
      -DUSE_NATIVE_ARCH=OFF
      -G Ninja
      -L
    ]

    ENV.append "CXXFLAGS", "-DPYBIND11_DETAILED_ERROR_MESSAGES"

    # NOTE: fix incompatiblities with newer versions of pybind11
    inreplace "libsrc/meshing/python_mesh.cpp" do |s|
      s.gsub! '"parentelements", [](Mesh & self)',
        '"parentelements", py::cpp_function([](Mesh & self)'
      s.gsub! '"parentsurfaceelements", [](Mesh & self)',
        '"parentsurfaceelements", py::cpp_function([](Mesh & self)'
      s.gsub! "}, py::keep_alive<0,1>())",
        "}, py::keep_alive<0,1>()))"
    end

    # Avoid ambiguous NCollection_Array1 constructors with OCCT 8
    inreplace "libsrc/occ/python_occ_shapes.cpp" do |s|
      s.gsub! "vpoles.size()-1", "int(vpoles.size())-1"           # lines 2538, 2560
      s.gsub! "vpoles.size()+degree", "int(vpoles.size())+degree" # lines 2539, 2540
    end

    system "cmake", "-S", ".", "-B", "build", *args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  post_install_steps do
    on_macos do
      write_file "python3.13/netgen_py313.pth",
        "import site; site.addsitedir('{{opt_prefix}}/Contents/Resources/lib/python3.13/site-packages/')",
        append_newline: true, base: :lib
    end

    on_linux do
      write_file "python3.13/netgen_py313.pth",
        "import site; site.addsitedir('{{opt_prefix}}/lib/python3.13/site-packages/')",
        append_newline: true, base: :lib
    end
  end

  def caveats
    <<~EOS
      this is a versioned formula so it is NOT linked in HOMBREW_PREFIX by default
      running brew test netgen currently fails with gcc if built with llvm

      netgen ships pybind11 v3.0.1 with the tarball release as an external dep
      use the provided pybind11 with tarball and NOT upstream homebrew-core's pybind11
    EOS
  end

  test do
    ENV["CC"] = formula_opt_bin("llvm")/"clang"
    ENV["CXX"] = formula_opt_bin("llvm")/"clang++"

    puts "-----------------------------------------------"
    puts "prefix = #{prefix}"
    puts "include = #{include}"
    puts "-----------------------------------------------"

    ng_include = if OS.mac?
      prefix/"Contents/Resources/include"
    else
      include/"include"
    end

    ng_lib = if OS.mac?
      prefix/"Contents/MacOS"
    else
      lib
    end

    (testpath/"test.cpp").write <<~EOS
      #include <meshing/meshing.hpp>
      int main() { return 0; }
    EOS

    if OS.mac?
      res = prefix/"Contents/Resources/include"
      system ENV.cxx, "test.cpp", "-I#{res}", "-I#{res}/include", "-L#{ng_lib}", "-lnglib", "-o", "test"
    else
      system ENV.cxx, "test.cpp", "-I#{ng_include}", "-L#{ng_lib}", "-lnglib", "-o", "test"
    end
    system "./test"

    py_site = Language::Python.site_packages("python3.13")
    ng_site = if OS.mac?
      opt_prefix/"Contents/Resources"/py_site
    else
      opt_prefix/py_site
    end

    ENV.prepend_path "PYTHONPATH", formula_opt_prefix("freecad/freecad/numpy@2.5.4_py313")/Language::Python.site_packages("python3.13")
    ENV.prepend_path "PYTHONPATH", ng_site
    system "python3.13", "-c", "import netgen, pyngcore; print(netgen.__file__)"
  end
end
