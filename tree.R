
# Set personal R package location
.libPaths(c(
  file.path(Sys.getenv("USERPROFILE"), "R", "library"),
  .libPaths()
))

library(rpart)

# Read dataset
file_path <- file.path(getwd(), "data.csv")

first_line <- readLines(file_path, n = 1, warn = FALSE)

if (grepl(",", first_line)) {
  data <- read.csv(file_path, header = TRUE)
} else {
  data <- read.table(
    file_path,
    header = TRUE,
    sep = "",
    check.names = TRUE
  )
}

# Remove extra spaces from column names
names(data) <- trimws(names(data))

# Display column names
print(names(data))

# Check required columns
required <- c(
  "Area_sqft",
  "Bedrooms",
  "Bathrooms",
  "Age_years",
  "Parking"
)

missing <- setdiff(required, names(data))

if (length(missing) > 0) {
  stop(paste("Missing columns:", paste(missing, collapse = ", ")))
}

# Create target category
data$Category <- factor(
  ifelse(data$Area_sqft < 1500, "Low", "High"),
  levels = c("Low", "High")
)

# Train decision tree
model <- rpart(
  Category ~ Area_sqft + Bedrooms + Bathrooms +
    Age_years + Parking,
  data = data,
  method = "class",
  control = rpart.control(
    minsplit = 2,
    minbucket = 1,
    cp = 0.01
  )
)

# Receive inputs from Flask
args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 5) {
  stop("Five inputs required")
}

new_house <- data.frame(
  Area_sqft = as.numeric(args[1]),
  Bedrooms = as.numeric(args[2]),
  Bathrooms = as.numeric(args[3]),
  Age_years = as.numeric(args[4]),
  Parking = as.numeric(args[5])
)

# Predict category
prediction <- predict(
  model,
  new_house,
  type = "class"
)

cat(as.character(prediction))
