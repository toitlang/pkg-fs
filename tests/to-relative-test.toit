// Copyright (C) 2023 Toitware ApS.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the tests/TESTS_LICENSE file.

import expect show *
import fs
import fs.posix
import fs.windows
import system
import host.directory

test-posix:
  expect-equals ".." (fs.to-relative "a" --base="a/b")
  expect-equals "b" (fs.to-relative "a/b" --base="a")
  expect-equals "../../b" (fs.to-relative "a/b" --base="a/c/d")
  expect-equals "../../b" (fs.to-relative "/a/b" --base="/a/c/d")
  expect-equals "../c/d" (fs.to-relative "/a/c/d" --base="/a/b" )
  expect-equals "." (fs.to-relative "/a/b" --base="/a/b")
  expect-equals "." (fs.to-relative "a/../b" --base="b/")
  expect-equals "." (fs.to-relative "/" --base="/")

test-windows:
  expect-equals ".." (fs.to-relative "a" --base="a/b")
  expect-equals "b" (fs.to-relative "a/b" --base="a")
  expect-equals "..\\..\\b" (fs.to-relative "a/b" --base="a/c/d")
  expect-equals "..\\..\\b" (fs.to-relative "c:\\a\\b" --base="c:\\a\\c\\d")
  expect-equals "c:\\a\\b" (fs.to-relative "c:\\a\\b" --base="h:\\a\\c\\d")
  expect-equals "..\\..\\b" (fs.to-relative "\\\\host\\share\\b" --base="\\\\host\\share\\a\\b")
  expect-equals "\\\\host\\share1\\b" (fs.to-relative "\\\\host\\share1\\b" --base="\\\\host\\share2\\a\\b")
  expect-equals "." (fs.to-relative "c:\\a\\b" --base="c:\\a\\b")
  expect-equals "." (fs.to-relative "c:\\" --base="c:\\")
  // The case of the drive letter doesn't matter.
  expect-equals "..\\b" (fs.to-relative "C:\\a\\b" --base="c:\\a\\c")

// The libraries for the platforms can be used on every platform.
test-all-platforms:
  expect-equals "../../b" (posix.to-relative "/a/b" --base="/a/c/d")
  expect-equals "b/c" (posix.to-relative "/a/b/c" --base="/a")
  expect-equals "../c:\\d" (posix.to-relative "/a/c:\\d" --base="/a/b")
  expect-equals "." (posix.to-relative "/a/b" --base="/a/b")

  expect-equals "..\\..\\b" (windows.to-relative "c:\\a\\b" --base="c:\\a\\c\\d")
  expect-equals "c:\\a\\b" (windows.to-relative "c:/a/b" --base="h:/a")
  expect-equals "..\\b" (windows.to-relative "\\\\host\\share\\b" --base="\\\\host\\share\\a")
  expect-equals "..\\b" (windows.to-relative "C:\\a\\b" --base="c:\\a\\c")
  expect-equals "." (windows.to-relative "C:\\a\\b" --base="c:\\a\\b")
  expect-equals "." (windows.to-relative "c:\\" --base="C:\\")

main:
  test-all-platforms
  if system.platform == system.PLATFORM-WINDOWS:
    test-windows
  else:
    test-posix
