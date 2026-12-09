## SLiM text -> slimr_script -> R code -> slimr_script -> SLiM text
round_trip <- function(slim_text) {
  code <- reconstruct(as_slimr_script(slim_text))
  script <- suppressWarnings(eval(parse(text = code), envir = new.env(parent = globalenv())))
  as_slim_text(script)
}

test_that("parse_block_head() reads SLiM 6 block headers", {
  h <- parse_block_head("s2 1000:2000 late()")
  expect_identical(h[c("block_id", "start", "end", "callback")],
                   list(block_id = "s2", start = "1000", end = "2000", callback = "late()"))

  h <- parse_block_head("species fox 1 early()")
  expect_identical(h$species, "fox")
  expect_identical(h$start, "1")

  h <- parse_block_head("ticks all 2: first()")
  expect_identical(h$species, "all")
  expect_identical(h$end, "")

  h <- parse_block_head("REC:(RUNTIME+1) early()")
  expect_identical(h$start, "REC")
  expect_identical(h$end, "(RUNTIME + 1)")

  h <- parse_block_head("mutationEffect(m2, p1)")
  expect_identical(h$callback, "mutationEffect(m2, p1)")
  expect_true(is.na(h$start))

  h <- parse_block_head("function (float)biallelicFrequencies(void)")
  expect_identical(h$block_id, "function")
})

test_that("as_slimr_script() handles an empty string", {
  expect_s3_class(as_slimr_script(""), "slimr_script")
})

test_that("tick expressions and open ranges survive a round trip", {
  out <- round_trip("initialize() { defineConstant(\"N\", 10); }
20*N early() { sim.simulationFinished(); }
1000: late() { catn(1); }
seq(10, 50, by=10) late() { catn(2); }")
  expect_match(out, "20 * N early()", fixed = TRUE)
  expect_match(out, "1000: late()", fixed = TRUE)
  expect_match(out, "seq(10, 50, by = 10) late()", fixed = TRUE)
})

test_that("a block without ticks runs in every tick", {
  out <- round_trip("initialize() { }
late() { catn(sim.cycle); }
100 late() { sim.simulationFinished(); }")
  expect_match(out, "\nlate() {", fixed = TRUE)
  expect_no_match(out, "1:100 late()", fixed = TRUE)
})

test_that("ticks are written without scientific notation", {
  expect_identical(tick_text(1e5), "100000")
  expect_identical(tick_text("REC"), "REC")
  s <- slim_script(slim_block(1, 1e6, late(), { catn(1) }))
  expect_match(as_slim_text(s), "1:1000000 late()", fixed = TRUE)
})

test_that("whole-number floats are kept as floats, but not inside strings", {
  out <- round_trip("initialize() { defineConstant(\"x\", 1.0); }
1 early() { catn(\"1.0: \" + x); }")
  expect_match(out, "defineConstant(\"x\", 1.0)", fixed = TRUE)
  expect_match(out, "catn(\"1.0: \" + x)", fixed = TRUE)
})

test_that("numeric literals keep their SLiM type and their form", {
  s <- as_slimr_script("initialize() { defineConstant(\"b\", 4.04e6); defineConstant(\"d\", 100000); x = c(0.0, 0.5, 1e-8); // 2.0
}")
  expect_match(reconstruct(s), "asFloat(4040000)", fixed = TRUE)
  out <- round_trip("initialize() { defineConstant(\"b\", 4.04e6); defineConstant(\"d\", 100000); x = c(0.0, 0.5, 1e-8); }")
  expect_match(out, "defineConstant(\"b\", 4040000.0)", fixed = TRUE)
  expect_match(out, "defineConstant(\"d\", 100000)", fixed = TRUE)
  expect_match(out, "c(0.0, 0.5, 1e-08)", fixed = TRUE)
})

test_that("for loops over several vectors survive a round trip", {
  out <- round_trip("initialize() {
  for (id in 1:2, sym in c(\"A\", \"B\")) catn(id + sym);
}")
  expect_match(out, "for (id in 1:2, sym in c(\"A\", \"B\"))", fixed = TRUE)
})

test_that("else-if chains survive a round trip", {
  out <- round_trip("initialize() {
  if (T) catn(1); else if (F) catn(2); else catn(3);
}")
  expect_match(out, "else if (F)", fixed = TRUE)
})

test_that("SLiM functions survive a round trip", {
  out <- round_trip("function (float$)half(numeric$ x) { return x / 2; }
initialize() { catn(half(3)); }")
  expect_match(out, "function (float$)half(numeric$ x) {", fixed = TRUE)
  expect_match(out, "return x/2;", fixed = TRUE)
})

test_that("an empty block keeps its braces in order", {
  out <- round_trip("initialize() { }
1 early() { }")
  expect_match(out, "1 early() {", fixed = TRUE)
  expect_no_match(out, "}\\s*\\{")
})
