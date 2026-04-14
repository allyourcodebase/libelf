const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const upstream = b.dependency("elfutils", .{});
    const zlib_dep = b.dependency("zlib", .{
        .target = target,
        .optimize = optimize,
    });

    const lib = portableStaticLibrary(b, "elf", target, optimize);
    portableLinkLibC(lib);

    const zlib_artifact = zlib_dep.artifact("z");
    portableLinkLibrary(lib, zlib_artifact);

    const libelf_sources = [_][]const u8{
        "elf_version.c",
        "elf_hash.c",
        "elf_error.c",
        "elf_fill.c",
        "elf_begin.c",
        "elf_next.c",
        "elf_rand.c",
        "elf_end.c",
        "elf_kind.c",
        "gelf_getclass.c",
        "elf_getbase.c",
        "elf_getident.c",
        "elf32_fsize.c",
        "elf64_fsize.c",
        "gelf_fsize.c",
        "elf32_xlatetof.c",
        "elf32_xlatetom.c",
        "elf64_xlatetof.c",
        "elf64_xlatetom.c",
        "gelf_xlate.c",
        "elf32_getehdr.c",
        "elf64_getehdr.c",
        "gelf_getehdr.c",
        "elf32_newehdr.c",
        "elf64_newehdr.c",
        "gelf_newehdr.c",
        "gelf_update_ehdr.c",
        "elf32_getphdr.c",
        "elf64_getphdr.c",
        "gelf_getphdr.c",
        "elf32_newphdr.c",
        "elf64_newphdr.c",
        "gelf_newphdr.c",
        "gelf_update_phdr.c",
        "elf_getarhdr.c",
        "elf_getarsym.c",
        "elf_rawfile.c",
        "elf_readall.c",
        "elf_cntl.c",
        "elf_getscn.c",
        "elf_nextscn.c",
        "elf_ndxscn.c",
        "elf_newscn.c",
        "elf32_getshdr.c",
        "elf64_getshdr.c",
        "gelf_getshdr.c",
        "gelf_update_shdr.c",
        "elf_strptr.c",
        "elf_rawdata.c",
        "elf_getdata.c",
        "elf_newdata.c",
        "elf_getdata_rawchunk.c",
        "elf_flagelf.c",
        "elf_flagehdr.c",
        "elf_flagphdr.c",
        "elf_flagscn.c",
        "elf_flagshdr.c",
        "elf_flagdata.c",
        "elf_memory.c",
        "elf_update.c",
        "elf32_updatenull.c",
        "elf64_updatenull.c",
        "elf32_updatefile.c",
        "elf64_updatefile.c",
        "gelf_getsym.c",
        "gelf_update_sym.c",
        "gelf_getversym.c",
        "gelf_getverneed.c",
        "gelf_getvernaux.c",
        "gelf_getverdef.c",
        "gelf_getverdaux.c",
        "gelf_getrel.c",
        "gelf_getrela.c",
        "gelf_update_rel.c",
        "gelf_update_rela.c",
        "gelf_getdyn.c",
        "gelf_update_dyn.c",
        "gelf_getmove.c",
        "gelf_update_move.c",
        "gelf_getsyminfo.c",
        "gelf_update_syminfo.c",
        "gelf_getauxv.c",
        "gelf_update_auxv.c",
        "gelf_getnote.c",
        "gelf_xlatetof.c",
        "gelf_xlatetom.c",
        "nlist.c",
        "gelf_getsymshndx.c",
        "gelf_update_symshndx.c",
        "gelf_update_versym.c",
        "gelf_update_verneed.c",
        "gelf_update_vernaux.c",
        "gelf_update_verdef.c",
        "gelf_update_verdaux.c",
        "elf_getphdrnum.c",
        "elf_getshdrnum.c",
        "elf_getshdrstrndx.c",
        "gelf_checksum.c",
        "elf32_checksum.c",
        "elf64_checksum.c",
        "libelf_crc32.c",
        "libelf_next_prime.c",
        "elf_clone.c",
        "gelf_getlib.c",
        "gelf_update_lib.c",
        "elf32_offscn.c",
        "elf64_offscn.c",
        "gelf_offscn.c",
        "elf_getaroff.c",
        "elf_gnu_hash.c",
        "elf_scnshndx.c",
        "elf32_getchdr.c",
        "elf64_getchdr.c",
        "gelf_getchdr.c",
        "elf_compress.c",
        "elf_compress_gnu.c",
    };

    const libeu_sources = [_][]const u8{
        "xasprintf.c",
        "xstrdup.c",
        "xstrndup.c",
        "xmalloc.c",
        "next_prime.c",
        // crc32.c is #included by libelf/libelf_crc32.c (renamed to __libelf_crc32)
        // so it must NOT be compiled separately to avoid symbol conflicts with zlib.
        "crc32_file.c",
        "eu-search.c",
        "color.c",
        "error.c",
        "printversion.c",
    };

    const cflags = [_][]const u8{
        "-D_GNU_SOURCE",
        "-DHAVE_CONFIG_H",
        "-std=gnu99",
        "-Wno-null-dereference",
    };

    portableAddCSourceFiles(lib, .{
        .root = upstream.path("libelf"),
        .files = &libelf_sources,
        .flags = &cflags,
    });

    portableAddCSourceFiles(lib, .{
        .root = upstream.path("lib"),
        .files = &libeu_sources,
        .flags = &cflags,
    });

    // Include paths
    portableAddIncludePath(lib, b.path("include")); // our config.h
    portableAddIncludePath(lib, upstream.path("libelf"));
    portableAddIncludePath(lib, upstream.path("lib"));
    portableAddIncludePath(lib, upstream.path("include"));

    // Install public headers
    lib.installHeader(upstream.path("libelf/libelf.h"), "libelf.h");
    lib.installHeader(upstream.path("libelf/gelf.h"), "gelf.h");
    lib.installHeader(upstream.path("libelf/nlist.h"), "nlist.h");

    b.installArtifact(lib);
}

// Portable helpers for Zig 0.14/0.15+ compatibility

const PortableAddCSourceFilesOptions = if (@hasDecl(std.Build.Module, "AddCSourceFilesOptions"))
    std.Build.Module.AddCSourceFilesOptions
else
    std.Build.Step.Compile.AddCSourceFilesOptions;

fn portableAddCSourceFiles(c: *std.Build.Step.Compile, options: PortableAddCSourceFilesOptions) void {
    if (@hasDecl(std.Build.Step.Compile, "addCSourceFiles")) {
        c.addCSourceFiles(options);
    } else {
        c.root_module.addCSourceFiles(options);
    }
}

fn portableLinkLibC(c: *std.Build.Step.Compile) void {
    if (@hasDecl(std.Build.Step.Compile, "linkLibC")) {
        c.linkLibC();
    } else {
        c.root_module.link_libc = true;
    }
}

fn portableLinkLibrary(c: *std.Build.Step.Compile, library: *std.Build.Step.Compile) void {
    if (@hasDecl(std.Build.Step.Compile, "linkLibrary")) {
        c.linkLibrary(library);
    } else {
        c.root_module.linkLibrary(library);
    }
}

fn portableAddIncludePath(c: *std.Build.Step.Compile, path: std.Build.LazyPath) void {
    if (@hasDecl(std.Build.Step.Compile, "addIncludePath")) {
        c.addIncludePath(path);
    } else {
        c.root_module.addIncludePath(path);
    }
}

fn portableStaticLibrary(b: *std.Build, name: []const u8, target: anytype, optimize: anytype) *std.Build.Step.Compile {
    if (@hasDecl(std.Build, "addStaticLibrary")) {
        return b.addStaticLibrary(.{
          .name = name,
          .target = target,
          .optimize = optimize,
        });
    } else {
        return b.addLibrary(.{
          .name = name,
          .linkage = .static,
          .root_module = b.createModule(.{ .target = target, .optimize = optimize }),
        });
    }
}
