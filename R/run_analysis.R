# Loads the workbook into SQLite, runs every query in sql/, saves charts.
# Run from the project folder: Rscript R/run_analysis.R
library(readxl)
library(DBI)
library(RSQLite)
library(dplyr)
library(ggplot2)

workbook <- "data/apotex_sales.xlsx"
if (!file.exists(workbook)) stop("Put the course workbook at ", workbook)

load_sheet <- function(sheet) {
  d <- read_excel(workbook, sheet = sheet)
  names(d) <- gsub("[^a-z0-9]+", "_", tolower(trimws(names(d))))
  mutate(d, across(where(~ inherits(.x, "POSIXct")), ~ format(.x, "%Y-%m-%d")))
}

con <- dbConnect(SQLite(), ":memory:")
dbWriteTable(con, "rx", load_sheet("Rx"))
dbWriteTable(con, "distribution", load_sheet("DrugDistribution"))

read_sql <- function(file) paste(readLines(file.path("sql", file)), collapse = "\n")
query    <- function(file) dbGetQuery(con, read_sql(file))

# 01_prepare.sql holds two statements, so split it (after dropping comments)
setup <- gsub("--[^\n]*", "", read_sql("01_prepare.sql"))
for (s in strsplit(setup, ";")[[1]]) if (nzchar(trimws(s))) dbExecute(con, s)

results <- list(
  join_check   = query("02_join_check.sql"),
  market_share = query("03_market_share.sql"),
  region       = query("04_region.sql"),
  dosage_form  = query("05_dosage_form.sql"),
  segment      = query("06_segment.sql"),
  discount     = query("07_discount.sql"))
for (n in names(results)) { cat("\n##", n, "\n"); print(as.data.frame(results[[n]])) }

orders <- query("08_order_cost.sql")
cat("\nSales vs distribution cost per order, Spearman correlation:",
    round(cor(orders$revenue, orders$distribution_cost, method = "spearman"), 2), "\n")
dbDisconnect(con)

# ---- Charts ----
blue <- "#2a78d6"; orange <- "#eb6834"
theme_set(theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), plot.title.position = "plot",
        plot.title = element_text(face = "bold")))
save_chart <- function(name, plot, h = 4.2)
  ggsave(file.path("charts", name), plot, width = 7.5, height = h, dpi = 150, bg = "white")

ms <- results$market_share
save_chart("market_share.png",
  ggplot(ms, aes(fiscal_year, share_pct, group = drug_supplier,
                 colour = drug_supplier == "Apotex")) +
    geom_line(linewidth = 1) + geom_point(size = 2.5) +
    geom_text(data = filter(ms, drug_supplier == "Apotex"),
              aes(label = paste0(share_pct, "%")), vjust = -1, colour = "grey20", size = 3.6) +
    geom_text(data = filter(ms, fiscal_year == max(fiscal_year)),
              aes(label = drug_supplier,
                  vjust = ifelse(drug_supplier == "Competitor A", -0.1,
                          ifelse(drug_supplier == "Competitor B", 1.1, 0.5))),
              hjust = -0.15, colour = "grey20", size = 3.6) +
    scale_colour_manual(values = c("TRUE" = blue, "FALSE" = "grey60"), guide = "none") +
    scale_x_continuous(breaks = 2013:2016, labels = paste0("FY", 2013:2016),
                       limits = c(2013, 2016.7)) +
    scale_y_continuous(limits = c(0, 70), labels = function(x) paste0(x, "%")) +
    labs(title = "Apotex lost share in FY2014 and has won most of it back",
         x = NULL, y = "Share of sales"))

df <- results$dosage_form
save_chart("profit_by_dosage_form.png", h = 5,
  ggplot(df, aes(profit / 1000, reorder(dosage_form, profit), fill = profit < 0)) +
    geom_col(width = 0.65) +
    scale_fill_manual(values = c("TRUE" = orange, "FALSE" = blue),
                      labels = c("TRUE" = "Loss", "FALSE" = "Profit"), name = NULL) +
    theme(legend.position = "top") +
    labs(title = "Four dosage forms lose money, led by spray",
         x = "Apotex profit, four years ($ thousands)", y = NULL))
