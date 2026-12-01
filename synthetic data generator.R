# ══════════════════════════════════════════════════════════════════════
# generate_synthetic_data.R  (FIXED)
# Creates synthetic version of LeveyJenningsData with dates in 2077
# ══════════════════════════════════════════════════════════════════════

library(tidyverse)
library(lubridate)

set.seed(2077)

# ── Read the original file ──
all_lines <- readLines("~/Documents/2261028 LeveyJenningsData copy SL.CSV")
cat("Read", length(all_lines), "lines from original file\n")

# ── Section headers to preserve as-is ──
section_names <- c("Gain", "Sensitivity", "% rCV",
                   "Laser Power", "Laser Delay", "Area Scaling Factor")

# ══════════════════════════════════════════════════════════════════════
# DATE SHIFT: Parse full datetime, add 51 years, format with 4-digit year
# ══════════════════════════════════════════════════════════════════════
shift_datetime <- function(dt_string) {
  dt_string <- str_trim(dt_string)
  
  # Try multiple formats the export might use
  dt <- suppressWarnings(mdy_hm(dt_string))
  if (is.na(dt)) dt <- suppressWarnings(mdy_hms(dt_string))
  if (is.na(dt)) dt <- suppressWarnings(mdy_hm(dt_string, tz = "UTC"))
  if (is.na(dt)) return(dt_string)  # give up, return as-is
  
  # Extract components and manually set year to +51
  new_year <- year(dt) + 51
  
  # Rebuild the datetime string explicitly with 4-digit year
  out <- sprintf("%d/%d/%04d %d:%02d",
                 month(dt), day(dt), new_year,
                 hour(dt), minute(dt))
  return(out)
}

# ══════════════════════════════════════════════════════════════════════
# JITTER numeric values ±3%
# ══════════════════════════════════════════════════════════════════════
jitter_value <- function(val_string) {
  val <- suppressWarnings(as.numeric(str_trim(val_string)))
  if (is.na(val)) return(val_string)
  
  noise_sd <- max(abs(val) * 0.03, 1)
  new_val <- val + rnorm(1, mean = 0, sd = noise_sd)
  
  # Preserve integer format if original was integer
  if (val == floor(val) && !grepl("\\.", val_string)) {
    return(as.character(round(new_val)))
  }
  
  # Preserve decimal places
  if (grepl("\\.", val_string)) {
    decimals <- nchar(sub(".*\\.", "", str_trim(val_string)))
    return(formatC(new_val, format = "f", digits = decimals))
  }
  
  return(as.character(round(new_val)))
}

# ══════════════════════════════════════════════════════════════════════
# PROCESS EVERY LINE
# ══════════════════════════════════════════════════════════════════════
synth_lines <- character(length(all_lines))

for (i in seq_along(all_lines)) {
  line <- all_lines[i]
  trimmed <- str_trim(line)
  
  # Keep section headers, blank lines, and column headers as-is
  if (trimmed %in% section_names || trimmed == "" || grepl("DateTime", line)) {
    synth_lines[i] <- line
    next
  }
  
  # Split by tab
  fields <- str_split(line, "\t")[[1]]
  
  # If first field looks like a date (starts with digit/digit)
  if (length(fields) > 1 && grepl("^\\d{1,2}/\\d{1,2}/", fields[1])) {
    
    # Shift the date
    fields[1] <- shift_datetime(fields[1])
    
    # Jitter all other fields (skip TRUE/FALSE flags)
    for (j in 2:length(fields)) {
      f <- str_trim(fields[j])
      if (f %in% c("TRUE", "FALSE", "True", "False", "")) {
        next
      } else {
        fields[j] <- jitter_value(fields[j])
      }
    }
  }
  
  synth_lines[i] <- paste(fields, collapse = "\t")
  
  # Progress indicator
  if (i %% 50 == 0) cat("Processed line", i, "of", length(all_lines), "\n")
}

# ══════════════════════════════════════════════════════════════════════
# VERIFY dates shifted correctly
# ══════════════════════════════════════════════════════════════════════
cat("\n── Verification ──\n")
date_lines <- synth_lines[grepl("^\\d{1,2}/\\d{1,2}/2077", synth_lines)]
cat("Lines with 2077 dates:", length(date_lines), "\n")
if (length(date_lines) > 0) {
  cat("First few dates:\n")
  for (d in head(date_lines, 5)) {
    cat("  ", str_extract(d, "^[^\t]+"), "\n")
  }
}

# ══════════════════════════════════════════════════════════════════════
# SAVE
# ══════════════════════════════════════════════════════════════════════
output_path <- "data/synthetic_LeveyJenningsData_2077.CSV"
dir.create("data", showWarnings = FALSE)
writeLines(synth_lines, output_path)

cat("\n✅ Synthetic data saved to:", output_path, "\n")
cat("   Total lines:", length(synth_lines), "\n")
