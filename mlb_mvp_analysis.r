# =============================================================================
# MLB MVP Candidate Analysis
# =============================================================================
# A custom weighted scoring system to identify the most valuable players (MVP)
# across both batters and pitchers using historical MLB statistics.
#
# Scoring System:
#   Batters  : Home Runs (HR), RBI, On-Base Percentage (OBP)
#   Pitchers : Wins (W), Earned Run Average (ERA), Strikeouts (SO)
# =============================================================================

# --- Setup -------------------------------------------------------------------

cat("\014")                                                  # Clear console
rm(list = ls())                                              # Clear environment
try(dev.off(dev.list()["RStudioGD"]), silent = TRUE)        # Clear plots
options(scipen = 100)                                        # Disable scientific notation

library(pacman)
p_load(tidyverse)

# --- Load Data ---------------------------------------------------------------

batters  <- read.csv("batters.csv")
pitchers <- read.csv("pitchers.csv")

# --- Batter Scoring ----------------------------------------------------------
# Eligibility: minimum 100 games played OR 300 at-bats
#
# Scoring weights:
#   HR  : 5 points per home run
#   RBI : 2 points per run batted in
#   OBP : tiered — above .450 (x5), .300-.450 (x3), below .300 (x1.5)

# Remove batters with zero at-bats (no meaningful stats)
batters <- batters %>% filter(AB != 0)

# Calculate On-Base Percentage
batters <- batters %>%
  mutate(OBP = round((H + BB) / (AB + BB), 3))

# Assign tiered OBP points
batters <- batters %>%
  mutate(OBP_points = case_when(
    OBP >  0.450              ~ OBP * 5.0,
    OBP >  0.300 & OBP <= 0.450 ~ OBP * 3.0,
    OBP <= 0.300              ~ OBP * 1.5
  ))

# Calculate HR and RBI points
batters <- batters %>%
  mutate(
    HR_points  = HR  * 5,
    RBI_points = RBI * 2
  )

# Compute total score and apply eligibility filter
batters <- batters %>%
  mutate(total_points = round(OBP_points + HR_points + RBI_points, 2)) %>%
  arrange(desc(total_points))

eligible_batters <- batters %>%
  filter(G >= 100 | AB >= 300) %>%
  select(Name, Age, total_points)

# --- Pitcher Scoring ---------------------------------------------------------
# Eligibility: minimum 40 games played
#
# Scoring weights:
#   W  : 5 points per win
#   SO : 2 points per strikeout
#   ERA: tiered — below 2.50 (x5), 2.50-3.00 (x3), above 3.00 (x1.5)

# Remove pitchers with zero games
pitchers <- pitchers %>% filter(G != 0)

# Calculate Earned Run Average
pitchers <- pitchers %>%
  mutate(ERA = round((9 * ER) / IP, 3))

# Assign tiered ERA points
pitchers <- pitchers %>%
  mutate(ERA_points = case_when(
    ERA <  2.50              ~ ERA * 5.0,
    ERA >= 2.50 & ERA <= 3.00 ~ ERA * 3.0,
    ERA >  3.00              ~ ERA * 1.5
  ))

# Calculate Win and Strikeout points
pitchers <- pitchers %>%
  mutate(
    W_points  = W  * 5,
    SO_points = SO * 2
  )

# Compute total score and apply eligibility filter
pitchers <- pitchers %>%
  mutate(total_points = round(ERA_points + W_points + SO_points, 2)) %>%
  arrange(desc(total_points))

eligible_pitchers <- pitchers %>%
  filter(G >= 40) %>%
  select(Name, Age, total_points)

# --- Combined MVP Ranking ----------------------------------------------------
# Merge batters and pitchers; aggregate points for two-way players

mvp_rankings <- bind_rows(eligible_batters, eligible_pitchers) %>%
  group_by(Name) %>%
  summarise(total_points = sum(total_points), .groups = "drop") %>%
  arrange(desc(total_points))

top_10 <- head(mvp_rankings, 10)

# --- Visualization -----------------------------------------------------------

ggplot(top_10, aes(x = reorder(Name, -total_points), y = total_points)) +
  geom_bar(stat = "identity", fill = "#4C72B0") +
  geom_text(aes(label = total_points), vjust = -0.5, size = 3.5) +
  labs(
    title    = "Top 10 MLB MVP Candidates",
    subtitle = "Ranked by custom weighted scoring across batting and pitching stats",
    x        = "Player",
    y        = "Total Points"
  ) +
  theme_minimal(base_size = 13) +
  theme(axis.text.x = element_text(angle = 35, hjust = 1))