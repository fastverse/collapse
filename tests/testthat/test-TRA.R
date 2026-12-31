context("TRA")



bmean <- base::mean

# rm(list = ls())
set.seed(101)
d <- na_insert(iris[1:4])
v <- d$Sepal.Length
m <- as.matrix(d)
f <- iris$Species

# For sweep
replace_NA <- function(x, y) `[<-`(x, is.na(x), value = y[is.na(x)])
replace <- function(x, y) `[<-`(y, is.na(x), value = NA)          # `[<-`(x, !is.na(x), value = y)
replace_fill <- function(x, y) y                                  # rep(y, length(x))
"%" <- function(x, y) x * (100 / y)
"-%%" <- function(x, y) x - (x %% y)
# "-+" <- function(x, y) x - y + bmean(x, na.rm = TRUE)


test_that("TRA performs like sweep", {
  ops <- c("replace_NA","replace_fill", "replace", "-", "+", "*", "/", "%", "%%", "-%%")
  for(i in ops) {
    expect_equal(drop(sweep(qM(v), 2L, bmean(v, na.rm = TRUE), i)), TRA(v, bmean(v, na.rm = TRUE), i))
    expect_equal(`attributes<-`(sweep(qM(m), 2L, colMeans(m, na.rm = TRUE), i), attributes(m)), TRA(m, colMeans(m, na.rm = TRUE), i))
    expect_equal(setNames(qDF(sweep(d, 2L, colMeans(qM(d), na.rm = TRUE), i)), names(d)), TRA(d, colMeans(qM(d), na.rm = TRUE), i))
  }
  for(i in ops) {
    expect_equal(unlist(Map(function(x, y) drop(sweep(qM(x), 2L, y, i)), rsplit(v, f), as.list(fmean(v, f))), use.names = FALSE),
                 TRA(v, fmean(v, f), i, f))
    expect_equal(`attributes<-`(do.call(rbind, Map(function(x, y) sweep(qM(x), 2L, y, i), lapply(rsplit(qDF(m), f), qM), mrtl(fmean(m, f)))), attributes(m)),
                 TRA(m, fmean(m, f), i, f))
    expect_equal(`attributes<-`(unlist2d(Map(function(x, y) sweep(x, 2L, y, i), rsplit(d, f), mrtl(qM(fmean(d, f)))), idcols = FALSE), attributes(d)),
                 TRA(d, fmean(d, f), i, f))
  }
})

test_that("TRA performs like built-in version", {
  for(i in c(0L, seq_len(10)[-4])) {
   expect_equal(TRA(v, fmean(v), i), fmean(v, TRA = i))
   expect_equal(TRA(m, fmean(m), i), fmean(m, TRA = i))
   expect_equal(TRA(d, fmean(d), i), fmean(d, TRA = i))
  }
 for(i in c(0L, seq_len(10))) {
   expect_equal(TRA(v, fmean(v, f), i, f), fmean(v, f, TRA = i))
   expect_equal(TRA(m, fmean(m, f), i, f), fmean(m, f, TRA = i))
   expect_equal(TRA(d, fmean(d, f), i, f), fmean(d, f, TRA = i))
 }
})

test_that("TRA performs like fbetween and fwithin", {
    expect_equal(TRA(v, fmean(v), 1L), fbetween(v, fill = TRUE))
    expect_equal(TRA(v, fmean(v), 2L), fbetween(v))
    expect_equal(TRA(v, fmean(v), 3L), fwithin(v))
    expect_equal(TRA(m, fmean(m), 1L), fbetween(m, fill = TRUE))
    expect_equal(TRA(m, fmean(m), 2L), fbetween(m))
    expect_equal(TRA(m, fmean(m), 3L), fwithin(m))
    expect_equal(TRA(d, fmean(d), 1L), fbetween(d, fill = TRUE))
    expect_equal(TRA(d, fmean(d), 2L), fbetween(d))
    expect_equal(TRA(d, fmean(d), 3L), fwithin(d))

    expect_equal(TRA(v, fmean(v, f), 1L, f), fbetween(v, f, fill = TRUE))
    expect_equal(TRA(v, fmean(v, f), 2L, f), fbetween(v, f))
    expect_equal(TRA(v, fmean(v, f), 3L, f), fwithin(v, f))
    expect_equal(TRA(v, fmean(v, f), 4L, f), fwithin(v, f, mean = "overall.mean"))
    expect_equal(TRA(m, fmean(m, f), 1L, f), fbetween(m, f, fill = TRUE))
    expect_equal(TRA(m, fmean(m, f), 2L, f), fbetween(m, f))
    expect_equal(TRA(m, fmean(m, f), 3L, f), fwithin(m, f))
    expect_equal(TRA(m, fmean(m, f), 4L, f), fwithin(m, f, mean = "overall.mean"))
    expect_equal(TRA(d, fmean(d, f), 1L, f), fbetween(d, f, fill = TRUE))
    expect_equal(TRA(d, fmean(d, f), 2L, f), fbetween(d, f))
    expect_equal(TRA(d, fmean(d, f), 3L, f), fwithin(d, f))
    expect_equal(TRA(d, fmean(d, f), 4L, f), fwithin(d, f, mean = "overall.mean"))
})

test_that("TRA gives errors for wrong input", {
  expect_warning(TRA(v, fmean(v), bla = 1))
  expect_warning(TRA(m, fmean(m), bla = 1))
  expect_warning(TRA(d, fmean(d), bla = 1))
  expect_error(TRA(v, 1:2))
  expect_error(TRA(m, 1:2))
  expect_error(TRA(d, 1:2))
  expect_error(TRA(v, as.character(fmean(v))))
  expect_error(TRA(m, as.character(fmean(m))))
  expect_error(TRA(d, as.character(fmean(d))))
  expect_error(TRA(v, fmean(v, f), "-", f[-1]))
  expect_error(TRA(m, fmean(m, f), "-", f[-1]))
  expect_error(TRA(d, fmean(d, f), "-", f[-1]))
  expect_error(TRA(v, fmean(v), 19L))
  expect_error(TRA(m, fmean(m), 19L))
  expect_error(TRA(d, fmean(d), 19L))
  expect_error(TRA(v, fmean(v), "bla"))
  expect_error(TRA(m, fmean(m), "bla"))
  expect_error(TRA(d, fmean(d), "bla"))
})


test_that("TRA modulus operations are exact", {
  y <- 1:200
  M <- outer(y, y) # Column j holds multiples of j
  storage.mode(M) <- "integer"
  g <- rep(y, each = 200L)
  for(X in list(M, M + 0)) { # Integer and double
    x <- as.vector(X)
    # Ungrouped
    for(j in y) {
      expect_true(all(TRA(X[, j], j, "%%") == 0))
      expect_true(all(TRA(X[, j], j, "-%%") == X[, j]))
    }
    expect_true(all(TRA(X, y, "%%") == 0))
    expect_true(all(TRA(X, y, "-%%") == X))
    expect_true(all(unlist(TRA(qDF(X), y, "%%")) == 0))
    expect_true(all(unlist(TRA(qDF(X), y, "-%%")) == x))
    # Grouped
    expect_true(all(TRA(x, y, "%%", g) == 0))
    expect_true(all(TRA(x, y, "-%%", g) == x))
    expect_true(all(TRA(cbind(x), cbind(y), "%%", g) == 0))
    expect_true(all(TRA(cbind(x), cbind(y), "-%%", g) == x))
    expect_true(all(TRA(list(x), list(y), "%%", g)[[1L]] == 0))
    expect_true(all(TRA(list(x), list(y), "-%%", g)[[1L]] == x))
  }
  # Decimals
  for(s in c(0.01, 0.05, 0.1, 0.2, 0.3, 0.7, 1.1)) {
    x <- round(-2000:2000 * s, 2)
    g <- rep(1:2, length.out = length(x))
    for(res in list(TRA(x, s, "%%"), TRA(x, c(s, s), "%%", g))) expect_true(all(abs(res) < s / 1000))
    for(res in list(TRA(x, s, "-%%"), TRA(x, c(s, s), "-%%", g))) expect_true(all(abs(res - x) < s / 1000))
  }
  # The tolerance should not affect large values: microseconds to seconds
  s <- 1767139200 + 0:999
  expect_identical(TRA(s * 1e6 + 999999, 1e6, "-%%"), s * 1e6)
  # Quotients outside the integer range, division by zero and missing values
  x <- c(1e10, 5, NA)
  g <- 1:3
  STATS <- c(3, 0, 3)
  for(op in c("%%", "-%%")) {
    res <- if(op == "%%") c(1, NaN, NA) else c(1e10 - 1, NaN, NA)
    expect_identical(TRA(x, STATS, op, g), res)
    expect_identical(TRA(cbind(x), cbind(STATS), op, g), cbind(x = res))
    expect_identical(TRA(list(x), list(STATS), op, g), list(res))
    for(i in g) expect_identical(TRA(x[i], STATS[i], op), res[i])
  }
})

test_that("TRA handles different data types as intended", {
  # Vector & Matrix: Simple
  expect_true(is.character(fnobs(na_insert(letters), TRA = "replace_NA")))
  expect_true(is.integer(fnobs(letters, TRA = "replace_fill")))
  expect_true(is.integer(fnobs(na_insert(letters), TRA = "replace")))
  for(i in c("-", "+", "*", "/", "%", "%%", "-%%"))  expect_error(fnobs(letters, TRA = i))
  expect_true(is.double(fnobs(na_insert(AirPassengers), TRA = "replace_NA")))
  expect_true(is.integer(fnobs(AirPassengers, TRA = "replace_fill")))
  expect_true(is.integer(fnobs(AirPassengers, TRA = "replace")))
  for(i in c("-", "+", "*", "/", "%", "%%", "-%%"))  expect_true(is.numeric(fnobs(AirPassengers, TRA = i)))
  expect_true(is.double(fnobs(na_insert(EuStockMarkets), TRA = "replace_NA")))
  expect_true(is.integer(fnobs(EuStockMarkets, TRA = "replace_fill")))
  expect_true(is.integer(fnobs(EuStockMarkets, TRA = "replace")))
  for(i in c("-", "+", "*", "/", "%", "%%", "-%%"))  expect_true(is.numeric(fnobs(EuStockMarkets, TRA = i)))
  # Vector & Matrix: Grouped
  set.seed(101)
  expect_error(fnobs(letters, sample.int(3, length(letters), TRUE), TRA = "replace_NA"))
  expect_true(is.integer(fnobs(letters, sample.int(3, length(letters), TRUE), TRA = "replace_fill")))
  expect_true(is.integer(fnobs(letters, sample.int(3, length(letters), TRUE), TRA = "replace")))
  for(i in c("-", "-+", "+", "*", "/", "%", "%%", "-%%"))  expect_error(fnobs(letters, sample.int(3, length(letters), TRUE), TRA = i))
  expect_true(is.double(fnobs(AirPassengers, sample.int(3, length(AirPassengers), TRUE), TRA = "replace_NA")))
  expect_true(is.integer(fnobs(AirPassengers, sample.int(3, length(AirPassengers), TRUE), TRA = "replace_fill")))
  expect_true(is.integer(fnobs(AirPassengers, sample.int(3, length(AirPassengers), TRUE), TRA = "replace")))
  for(i in c("-", "-+", "+", "*", "/", "%", "%%", "-%%"))  expect_true(is.numeric(fnobs(AirPassengers, sample.int(3, length(AirPassengers), TRUE), TRA = i)))
  expect_true(is.double(fnobs(EuStockMarkets, sample.int(3, nrow(EuStockMarkets), TRUE), TRA = "replace_NA")))
  expect_true(is.integer(fnobs(EuStockMarkets, sample.int(3, nrow(EuStockMarkets), TRUE), TRA = "replace_fill")))
  expect_true(is.integer(fnobs(EuStockMarkets, sample.int(3, nrow(EuStockMarkets), TRUE), TRA = "replace")))
  for(i in c("-", "-+", "+", "*", "/", "%", "%%", "-%%"))  expect_true(is.numeric(fnobs(EuStockMarkets, sample.int(3, nrow(EuStockMarkets), TRUE),  TRA = i)))

  # Date Frame: Simple
  expect_equal(vtypes(fndistinct(wlddev, TRA = "replace_NA")), vtypes(wlddev))
  expect_equal(unname(vtypes(fndistinct(wlddev, TRA = "replace"))), rep("integer", 13))
  expect_equal(unname(vtypes(fndistinct(wlddev, TRA = "replace_fill"))), rep("integer", 13))
  expect_equal(vtypes(fmode(wlddev, TRA = "replace_NA")), vtypes(wlddev))
  expect_equal(vtypes(ffirst(wlddev, TRA = "replace_NA")), vtypes(wlddev))
  expect_equal(vtypes(flast(wlddev, TRA = "replace_NA")), vtypes(wlddev))
  expect_equal(vtypes(fmode(wlddev, TRA = "replace_fill")), vtypes(wlddev))
  expect_equal(vtypes(ffirst(wlddev, TRA = "replace_fill")), vtypes(wlddev))
  expect_equal(vtypes(flast(wlddev, TRA = "replace_fill")), vtypes(wlddev))
  expect_equal(vtypes(fmode(wlddev, TRA = "replace")), vtypes(wlddev))
  expect_equal(vtypes(ffirst(wlddev, TRA = "replace")), vtypes(wlddev))
  expect_equal(vtypes(flast(wlddev, TRA = "replace")), vtypes(wlddev))
  for(i in c("-", "+", "*", "/", "%", "%%", "-%%")) expect_equal(unname(vtypes(fnobs(nv(wlddev), TRA = i))), rep("double", 7))
  for(i in c("-", "+", "*", "/", "%", "%%", "-%%")) expect_error(fnobs(wlddev, TRA = i))
  # Date Frame: Grouped
  expect_equal(unname(vtypes(fndistinct(wlddev, wlddev$iso3c, TRA = "replace"))), rep("integer", 13))
  expect_equal(unname(vtypes(fndistinct(wlddev, wlddev$iso3c, TRA = "replace_fill"))), rep("integer", 13))
  expect_error(fndistinct(wlddev, wlddev$iso3c, TRA = "replace_NA"))
  expect_equal(vtypes(fmode(wlddev, wlddev$iso3c, TRA = "replace_NA")), vtypes(wlddev))
  expect_equal(vtypes(ffirst(wlddev, wlddev$iso3c, TRA = "replace_NA")), vtypes(wlddev))
  expect_equal(vtypes(flast(wlddev, wlddev$iso3c, TRA = "replace_NA")), vtypes(wlddev))
  expect_equal(vtypes(fmode(wlddev, wlddev$iso3c, TRA = "replace_fill")), vtypes(wlddev))
  expect_equal(vtypes(ffirst(wlddev, wlddev$iso3c, TRA = "replace_fill")), vtypes(wlddev))
  expect_equal(vtypes(flast(wlddev, wlddev$iso3c, TRA = "replace_fill")), vtypes(wlddev))
  expect_equal(vtypes(fmode(wlddev, wlddev$iso3c, TRA = "replace")), vtypes(wlddev))
  expect_equal(vtypes(ffirst(wlddev, wlddev$iso3c, TRA = "replace")), vtypes(wlddev))
  expect_equal(vtypes(flast(wlddev, wlddev$iso3c, TRA = "replace")), vtypes(wlddev))
  for(i in c("-", "-+", "+", "*", "/", "%", "%%", "-%%")) expect_equal(unname(vtypes(fnobs(nv(wlddev), wlddev$iso3c, TRA = i))), rep("double", 7))
  for(i in c("-", "-+", "+", "*", "/", "%", "%%", "-%%")) expect_error(fnobs(wlddev, wlddev$iso3c, TRA = i))

})

test_that("TRA gives the same result for integer and double data", {
  xi <- c(5L, NA, 3L, -4L, 8L, 1L)
  g <- c(1L, 1L, 2L, 3L, 3L, 2L)
  expect_equal(fsum(c(1L, 2L, 3L, 4L), c(1, 1, 2, 2), TRA = "/"), c(1/3, 2/3, 3/7, 4/7))
  expect_equal(fmean(xi, g, TRA = "-"), c(0, NA, 1, -6, 6, -1))
  mi <- cbind(a = xi, b = rev(xi))
  todbl <- function(x) {
    if(is.list(x)) x[] <- lapply(x, as.double) else storage.mode(x) <- "double"
    x
  }
  for(x in list(xi, xi > 2L, mi, mi > 2L, qDF(mi))) {
    xd <- todbl(x)
    for(op in c("-", "-+", "+", "*", "/", "%", "%%", "-%%")) {
      for(rm in c(TRUE, FALSE)) {
        STATS <- fmax(x, g, na.rm = rm) # Integer, with a missing value if na.rm = FALSE
        expect_equal(TRA(x, STATS, op, g), TRA(xd, todbl(STATS), op, g))
        expect_equal(TRA(xd, STATS, op, g), TRA(xd, todbl(STATS), op, g))
      }
      if(op != "-+") expect_equal(fmax(x, TRA = op), fmax(xd, TRA = op))
    }
  }
  # Division by zero
  expect_equal(fsum(c(1L, -1L, 2L), c(1, 1, 2), TRA = "/"), c(Inf, -Inf, 1))
})

test_that("TRA by reference works with integer data", {
  x <- c(6L, NA, 7L, 1L)
  g <- c(1L, 1L, 2L, 2L)
  setTRA(x, c(4L, 2L), "+", g)
  expect_identical(x, c(10L, NA, 9L, 3L))
  setTRA(x, c(4L, 0L), "/", g) # Decimals are truncated, and integers cannot be infinite
  expect_identical(x, c(2L, NA, NA, NA))
  m <- cbind(c(6L, NA, 7L, 1L))
  setTRA(m, cbind(c(4L, 2L)), "+", g)
  expect_identical(m, cbind(c(10L, NA, 9L, 3L)))
  # Same as truncating the result
  for(op in c("-", "-+", "+", "*", "/", "%", "%%", "-%%")) {
    x <- c(5L, NA, 3L, -4L)
    res <- as.integer(TRA(x, c(3L, -7L), op, g))
    setTRA(x, c(3L, -7L), op, g)
    expect_identical(x, res)
  }
  # Exact results should not be truncated to the next lower integer
  y <- 1:100
  M <- outer(y, y) # Column j holds multiples of j
  storage.mode(M) <- "integer"
  g <- rep(y, each = 100L)
  for(op in c("/", "%")) {
    STATS <- if(op == "/") y else 100L * y
    # Ungrouped
    for(j in y) {
      x <- M[, j]
      setTRA(x, STATS[j], op)
      expect_identical(x, y)
    }
    X <- M + 0L
    setTRA(X, STATS, op)
    expect_identical(X, row(M))
    X <- qDF(M)
    setTRA(X, STATS, op)
    expect_identical(unlist(X, use.names = FALSE), c(row(M)))
    # Grouped
    x <- c(M)
    setTRA(x, STATS, op, g)
    expect_identical(x, c(row(M)))
    X <- cbind(c(M))
    setTRA(X, cbind(STATS), op, g)
    expect_identical(X, cbind(c(row(M))))
    X <- list(c(M))
    setTRA(X, list(STATS), op, g)
    expect_identical(X, list(c(row(M))))
  }
})
