import { assertEquals, assertThrows } from "jsr:@std/assert@1";
import { chunk, cleanPaths } from "./logic.ts";

Deno.test("chunk splits into pieces of at most size", () => {
  assertEquals(chunk([1, 2, 3, 4, 5], 2), [[1, 2], [3, 4], [5]]);
  assertEquals(chunk([], 2), []);
  assertEquals(chunk([1, 2], 5), [[1, 2]]);
});

Deno.test("chunk default size stays under the API limit", () => {
  const parts = chunk(Array.from({ length: 1201 }, (_, i) => i));
  assertEquals(parts.map((p) => p.length), [500, 500, 201]);
});

Deno.test("chunk rejects a non-positive size", () => {
  assertThrows(() => chunk([1], 0));
});

Deno.test("cleanPaths drops null, empty and duplicate paths", () => {
  assertEquals(
    cleanPaths([
      { storage_path: "a/1.jpg" },
      { storage_path: null },
      { storage_path: "" },
      { storage_path: "a/1.jpg" },
      { storage_path: "a/2.jpg" },
    ]),
    ["a/1.jpg", "a/2.jpg"],
  );
});
