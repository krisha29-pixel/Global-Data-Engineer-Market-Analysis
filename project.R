# Load necessary libraries
# install.packages(c("shiny", "tidyverse", "stringr", "dplyr")) # Uncomment to install
library(shiny)
library(tidyverse)
library(stringr)
library(dplyr)
library(ggplot2)

# --- 1. Data Loading and Pre-processing (Run once on app startup) ---

data_path <- "postings.csv"
if (!file.exists(data_path)) {
  stop(paste("File not found at:", data_path, ". Please ensure 'postings.csv' is correctly loaded."))
}
df_raw <- read_csv(data_path, show_col_types = FALSE)

# Standardize column names
df <- df_raw %>% 
  rename(
    level = `job level`,
    type = job_type,
    location = job_location
  )

# Clean and standardize categorical variables
df <- df %>%
  mutate(
    # Clean Job Level
    level = str_trim(level),
    level = case_when(
      is.na(level) | level == "" ~ "Unspecified",
      TRUE ~ level
    ),
    level = str_replace_all(level, "[- ]", "-"),
    level = str_to_title(level),
    
    # Clean Job Type
    type = str_trim(type),
    type = case_when(
      is.na(type) | type == "" ~ "Unspecified",
      TRUE ~ type
    ),
    type = str_to_title(type),
    
    # Extract Country
    country = case_when(
      is.na(search_country) | search_country == "" ~ "Unknown",
      TRUE ~ search_country
    )
  )

# Pre-calculate list of unique, cleaned job levels and countries for controls
available_levels <- sort(unique(df$level))
available_countries <- sort(unique(df$country[df$country != "Unknown"]))

# --- 2. User Interface (UI) ---

ui <- fluidPage(
  titlePanel("Global Data Engineer Market Analysis"),
  
  # Add a theme for better aesthetics
  tags$head(
    tags$style(HTML("
      /* Custom Styling */
      .well { background-color: #f7f7f7; border-radius: 8px; }
      .shiny-input-container { margin-bottom: 15px; }
      .plot-title { font-size: 1.5em; font-weight: bold; color: #1e3a8a; margin-top: 20px; border-bottom: 2px solid #bfdbfe; padding-bottom: 5px;}
      .nav-tabs > li > a { color: #0056b3; }
      body { font-family: 'Inter', sans-serif; background-color: #f8fafc; }
    "))
  ),
  
  tabsetPanel(
    
    # --- About Tab ---
    tabPanel("About",
             div(style = "padding: 20px;",
                 h2("Project Overview: Global Data Engineer Market"),
                 hr(),
                 p(strong("Course:"), " Data Science Lab 1 (MTH 208)"),
                 p(strong("Goal:"), "To analyze LinkedIn Data Engineer job postings to identify current market trends, geographical patterns, and in-demand skills, as outlined in the team's project proposal."),
                 
                 h3("Data & Methodology"),
                 p(strong("Data Source:"), " Kaggle dataset: LinkedIn Data Engineer Job Postings (postings.csv)."),
                 p(strong("Data Fields:"), " Includes job title, company, location, job level, job type, job summary, and job skills."),
                 p(strong("Methods:"), "Data was cleaned and standardized across key columns (`job level`, `job_type`, `search_country`). Skills were extracted via tokenization (splitting the comma-separated `job_skills` string) and then counted to determine frequency and demand. This allows for drill-down analysis on skill demand by country and job type distribution by job level."),
                 
                 h3("Interactive Analysis Tabs"),
                 p("The application now has two main analysis tabs:"),
                 tags$ul(
                   tags$li(strong("Global Demand & Skills:"), " High-level overview of country, city, and overall skill demand."),
                   tags$li(strong("Regional & Type Analysis:"), " Interactive plots filtered by Country and Job Level.")
                 )
             )
    ),
    
    # --- NEW: Global Demand Tab ---
    tabPanel("Global Demand & Skills",
             div(style = "padding: 20px;",
                 h2("Overall Market Overview"),
                 fluidRow(
                   column(6, 
                          div(class = "plot-title", "Total Job Postings by Country (Top 15)"),
                          plotOutput("country_bar_plot", height = "400px")
                   ),
                   column(6, 
                          div(class = "plot-title", "Total Job Postings by City (Top 15)"),
                          plotOutput("city_bar_plot", height = "400px")
                   )
                 ),
                 fluidRow(
                   column(12, 
                          div(class = "plot-title", "Top 15 Global Skills Demand"),
                          plotOutput("global_skills_plot", height = "450px")
                   )
                 )
             )
    ),
    
    # --- Original Analysis Tab (RENAMED) ---
    tabPanel("Regional & Type Analysis",
             sidebarLayout(
               sidebarPanel(
                 h3("Interactive Controls"),
                 p("Adjust the filters below to explore market trends."),
                 
                 # Control 1: Country Selection (for Top Skills Plot)
                 selectInput("country_filter", 
                             label = strong("1. Filter Top Skills by Country:"),
                             choices = c("All Countries", available_countries),
                             selected = "United States"),
                 
                 # Control 2: Job Level Selection (for Job Type Plot)
                 radioButtons("level_filter",
                              label = strong("2. Filter Job Type Distribution by Job Level:"),
                              choices = available_levels,
                              selected = "Mid-Senior")
               ),
               
               mainPanel(
                 fluidRow(
                   # Plot 1: Top Skills Plot (Filtered by Country)
                   column(12, 
                          div(class = "plot-title", "Top 15 Most Demanded Skills (Filtered)"),
                          plotOutput("skills_plot", height = "450px")
                   ),
                   # Plot 2: Job Type Distribution Plot (Filtered by Job Level)
                   column(12, 
                          div(class = "plot-title", "Job Type Distribution by Level (Filtered)"),
                          plotOutput("job_type_plot", height = "400px")
                   )
                 )
               )
             )
    )
  )
)

# --- 3. Server Logic ---

server <- function(input, output) {
  
  # === NEW: Global Demand Plots (Global Demand & Skills Tab) ===
  
  # Reactive Data 3: Job Postings by Country (Global)
  country_counts_data <- reactive({
    df %>%
      filter(country != "Unknown") %>%
      group_by(country) %>%
      summarise(count = n(), .groups = 'drop') %>%
      arrange(desc(count)) %>%
      head(15)
  })
  
  # Plot 3: Job Postings by Country
  output$country_bar_plot <- renderPlot({
    plot_data <- country_counts_data()
    
    ggplot(plot_data, aes(x = reorder(country, count), y = count, fill = count)) +
      geom_bar(stat = "identity") +
      coord_flip() +
      scale_fill_gradient(low = "#d9f99d", high = "#4d7c0f") + 
      labs(x = "Country", y = "Total Job Postings") +
      theme_minimal() +
      theme(legend.position = "none", plot.title = element_blank())
  })
  
  # Reactive Data 4: Job Postings by City (Global)
  city_counts_data <- reactive({
    df %>%
      filter(!is.na(search_city) & search_city != "") %>%
      group_by(search_city) %>%
      summarise(count = n(), .groups = 'drop') %>%
      arrange(desc(count)) %>%
      head(15)
  })
  
  # Plot 4: Job Postings by City
  output$city_bar_plot <- renderPlot({
    plot_data <- city_counts_data()
    
    ggplot(plot_data, aes(x = reorder(search_city, count), y = count, fill = count)) +
      geom_bar(stat = "identity") +
      coord_flip() +
      scale_fill_gradient(low = "#fef3c7", high = "#b45309") + 
      labs(x = "City", y = "Total Job Postings") +
      theme_minimal() +
      theme(legend.position = "none", plot.title = element_blank())
  })
  
  # Reactive Data 5: Top Global Skills (Overall)
  global_skills_data <- reactive({
    df %>%
      filter(!is.na(job_skills) & job_skills != "") %>%
      mutate(skill_list = str_split(job_skills, pattern = ", ")) %>%
      unnest(skill_list) %>%
      mutate(skill = str_trim(str_to_lower(skill_list))) %>%
      group_by(skill) %>%
      summarise(count = n(), .groups = 'drop') %>%
      arrange(desc(count)) %>%
      head(15)
  })
  
  # Plot 5: Top Global Skills
  output$global_skills_plot <- renderPlot({
    plot_data <- global_skills_data()
    
    ggplot(plot_data, aes(x = reorder(skill, count), y = count, fill = count)) +
      geom_bar(stat = "identity") +
      coord_flip() +
      scale_fill_gradient(low = "#e0f2fe", high = "#0c4a6e") + 
      labs(x = "Skill", y = "Number of Job Postings Mentioning Skill") +
      theme_minimal() +
      theme(
        axis.text.y = element_text(size = 12),
        axis.text.x = element_text(size = 10),
        legend.position = "none",
        plot.title = element_blank()
      )
  })
  
  
  # === Original Analysis Plots (Regional & Type Analysis Tab) ===
  
  # --- Reactive Data Preparation for Skills Plot ---
  
  # Filters the main dataframe based on the selected country
  filtered_skills_data <- reactive({
    data_to_filter <- df
    
    if (input$country_filter != "All Countries") {
      data_to_filter <- data_to_filter %>%
        filter(country == input$country_filter)
    }
    
    # Tokenize and count skills for the filtered data
    skill_counts <- data_to_filter %>%
      filter(!is.na(job_skills) & job_skills != "") %>%
      mutate(skill_list = str_split(job_skills, pattern = ", ")) %>%
      unnest(skill_list) %>%
      mutate(skill = str_trim(str_to_lower(skill_list))) %>%
      group_by(skill) %>%
      summarise(count = n(), .groups = 'drop') %>%
      arrange(desc(count)) %>%
      head(15) # Show top 15 skills
    
    return(skill_counts)
  })
  
  # Plot 1: Top 15 Skills Bar Chart
  output$skills_plot <- renderPlot({
    plot_data <- filtered_skills_data()
    
    if (nrow(plot_data) == 0) {
      return(ggplot() + 
               annotate("text", x = 0.5, y = 0.5, 
                        label = paste("No skill data available for", input$country_filter, "."), 
                        size = 6, color = "gray50") +
               theme_void())
    }
    
    ggplot(plot_data, aes(x = reorder(skill, count), y = count, fill = count)) +
      geom_bar(stat = "identity") +
      coord_flip() +
      # Use a professional color palette
      scale_fill_gradient(low = "#bfdbfe", high = "#1e3a8a") + 
      labs(
        x = "Skill",
        y = "Number of Job Postings Mentioning Skill",
        title = paste("Top 15 Skills in", input$country_filter)
      ) +
      theme_minimal() +
      theme(
        axis.text.y = element_text(size = 12),
        axis.text.x = element_text(size = 10),
        legend.position = "none",
        plot.title = element_blank() # Title is handled by the div tag
      )
  })
  
  # --- Reactive Data Preparation for Job Type Plot ---
  
  # Filters the main dataframe based on the selected job level
  filtered_job_type_data <- reactive({
    df %>%
      filter(level == input$level_filter) %>%
      group_by(type) %>%
      summarise(count = n(), .groups = 'drop') %>%
      # Calculate percentage for better visualization
      mutate(percentage = count / sum(count) * 100)
  })
  
  # Plot 2: Job Type Distribution Bar Chart
  output$job_type_plot <- renderPlot({
    plot_data <- filtered_job_type_data()
    
    # Define a custom color palette
    custom_colors <- c("Remote" = "#10b981", "Onsite" = "#f59e0b", "Hybrid" = "#3b82f6", "Unspecified" = "gray70")
    
    ggplot(plot_data, aes(x = type, y = percentage, fill = type)) +
      geom_bar(stat = "identity", width = 0.7) +
      geom_text(aes(label = paste0(round(percentage, 1), "%")), 
                vjust = -0.5, size = 5, color = "#333333") +
      scale_fill_manual(values = custom_colors) +
      labs(
        x = "Job Type (Remote, Onsite, Hybrid)",
        y = "Percentage of Total Postings",
        title = paste("Job Type for Level:", input$level_filter)
      ) +
      ylim(0, max(plot_data$percentage) * 1.1) + # Set y limit to give space for labels
      theme_minimal() +
      theme(
        axis.title.x = element_text(margin = margin(t = 15), size = 12, face = "bold"),
        axis.title.y = element_text(size = 12, face = "bold"),
        axis.text.x = element_text(size = 12),
        legend.position = "top",
        plot.title = element_blank() # Title is handled by the div tag
      )
  })
}

# Run the application 
shinyApp(ui = ui, server = server)
