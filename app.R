library(shiny)
library(bslib)
library(dplyr)
library(networkD3)
library(htmlwidgets)

ui <- page_sidebar(
  title = "Colorado Concussion Research Laboratory",
  theme = bs_theme(bootswatch = "cerulean"),
  
  sidebar = sidebar(
    position = "left",
    width = "30%",
    
    accordion( 
      # Accordion for instructions and such
      accordion_panel(
        "Legend & Instructions",
        tags$div(
          style = "font-family: Arial; font-size: 14px; line-height: 1.5;",
          # Define dots
          tags$ul(
            style = "list-style-type: none; padding-left: 0;",
            # Presentations
            tags$li(
              HTML(
                paste0(
                  "<span style='
              display:inline-block;
              width:14px;
              height:14px;
              border-radius:50%;
              background-color:#8fc4ec;
              margin-right:8px;
              vertical-align:middle;'>
             </span>",
                  "<b>2026 Presentations</b>"
                )
              )
            ),
            # Domains
            tags$li(
              HTML(
                paste0(
                  "<span style='
              display:inline-block;
              width:14px;
              height:14px;
              border-radius:50%;
              background-color:#004C84;
              margin-right:8px;
              vertical-align:middle;'>
             </span>",
                  "<b>Area of Focus / Domain</b>"
                )
              )
            )
          ),
          # Add instructions
          tags$hr(style = "margin:8px 0; border-top:1px solid #ccc;"),
          tags$ul(
            style = "margin-left:-10px; padding-left:20px;",
            tags$li("Click on a presentation circle to view the title"),
            tags$li("Drag any circle to reposition it"),
            tags$li("Use the checkboxes below to select or de-select domains")
          )
        )
      ),
      
      # Accordion for Domain input
      accordion_panel(
        "Area of Focus / Domain",
        checkboxGroupInput(
          "domain",
          label = "Area of Focus / Domain",
          choices =  c("Sleep", "Clinical", "Movement", "Exercise", "Psychosoc."),
          selected =  c("Sleep", "Clinical", "Movement", "Exercise", "Psychosoc.")
        )
      ),
    )
  ),
  
  # Card for the force network
  card(
    card_header("2026 Colorado Concussion Lab PRiSM Presentations"),
    forceNetworkOutput("force", height = "650px")
  )
)

# server
server <- function(input, output, session) {
  
  presentations <- c("Consistency is Key: Irregular Sleep Timing and Delayed Recovery Following Adolescent Concussion (Donahue CC)",
                     "The Interaction Between Concussion and Oral Contraceptive Use: Associations with Depressive Symptoms, Mobility Impairment, and Fatigue (Richardson KL)",
                     "Smartphone-Assessed Spatiotemporal Gait Parameters Differ Between Adolescents With and Without Concussion (Kniss JK)",
                     "Is Psychological Readiness to Return to Sport Associated With Post-Concussion Exercise or Subsequent Injury? (Richardson KL)",
                     "The interaction between biological sex and early physical activity on post-concussion outcomes (Wunderlich L)",
                     "The impact of resistance training on Concussion Recovery in Adolescents (Hurlburt KD)",
                     "Concussion Symptom Resolution Expectations and Subsequent Development of Persisting Symptoms after Adolescent Concussion (Moseley R)")
  
  domains <- c("Sleep", "Clinical", "Movement", "Exercise", "Psychosoc.")

  connections <- data.frame(
    source = c("Consistency is Key: Irregular Sleep Timing and Delayed Recovery Following Adolescent Concussion (Donahue CC)",
               "Consistency is Key: Irregular Sleep Timing and Delayed Recovery Following Adolescent Concussion (Donahue CC)",
               "The Interaction Between Concussion and Oral Contraceptive Use: Associations with Depressive Symptoms, Mobility Impairment, and Fatigue (Richardson KL)",
               "The Interaction Between Concussion and Oral Contraceptive Use: Associations with Depressive Symptoms, Mobility Impairment, and Fatigue (Richardson KL)",
               "The Interaction Between Concussion and Oral Contraceptive Use: Associations with Depressive Symptoms, Mobility Impairment, and Fatigue (Richardson KL)",
               "Smartphone-Assessed Spatiotemporal Gait Parameters Differ Between Adolescents With and Without Concussion (Kniss JK)",
               "Is Psychological Readiness to Return to Sport Associated With Post-Concussion Exercise or Subsequent Injury? (Richardson KL)",
               "Is Psychological Readiness to Return to Sport Associated With Post-Concussion Exercise or Subsequent Injury? (Richardson KL)",
               "The interaction between biological sex and early physical activity on post-concussion outcomes (Wunderlich L)",
               "The interaction between biological sex and early physical activity on post-concussion outcomes (Wunderlich L)",
               "The impact of resistance training on Concussion Recovery in Adolescents (Hurlburt KD)",
               "Concussion Symptom Resolution Expectations and Subsequent Development of Persisting Symptoms after Adolescent Concussion (Moseley R)",
               "Concussion Symptom Resolution Expectations and Subsequent Development of Persisting Symptoms after Adolescent Concussion (Moseley R)"
               ),
    target = c("Sleep", "Clinical", "Psychosoc.", "Movement", "Clinical", "Movement", "Psychosoc.", "Exercise", "Exercise", "Clinical", "Exercise", "Psychosoc.", "Clinical"),
    value = c(0.8, 0.2, 0.25, 0.25, 0.5, 0.8, 0.5, 0.5, 0.8, 0.2, 0.8, 0.4, 0.7),
    stringsAsFactors = FALSE)
 
  # click action
  MyClickScript <- "
    if (d.group === 'Presentation') { 
      d3.select('#toast').remove();
      d3.select('body')
        .append('div')
        .attr('id', 'toast')
        .style('position', 'fixed')
        .style('bottom', '20px')
        .style('left', '50%')
        .style('transform', 'translateX(-50%)')
        .style('background', '#0072B2')
        .style('color', 'white')
        .style('padding', '10px 15px')
        .style('border-radius', '6px')
        .style('font-family', 'Arial')
        .style('font-size', '15px')
        .style('opacity', 0)
        .html('<span style=\"font-weight:700;\">Title:</span> ' + d.name)
        .transition().duration(200).style('opacity', 1);
  
      // visible for 6000ms, then fades out for 400ms
      setTimeout(function(){
        d3.select('#toast').transition().duration(400).style('opacity',0).remove();
      }, 6000);
    }
  "

  # Network
  output$force <- renderForceNetwork({
    
    # filter by domain if input changes
    selected_domains <- input$domain
    connected_edges <- connections %>% dplyr::filter(target %in% selected_domains)
    connected_presentations <- unique(connected_edges$source)
    
    # make the nodes df that forceNetwork expects as input
    nodes <- data.frame(
      name = c(connected_presentations, selected_domains),
      group = c(rep("Presentation", length(connected_presentations)),
                rep("Domain", length(selected_domains))),
      nodesize = c(rep(100, length(connected_presentations)), # sets the size of the nodes
                   rep(1500, length(selected_domains))),
      stringsAsFactors = FALSE)
    
    links <- connected_edges
    links$source <- match(links$source, nodes$name) - 1
    links$target <- match(links$target, nodes$name) - 1
  
    # actual forceNetwork part
    fn <- forceNetwork(
      Links = links,
      Nodes = nodes,
      Source = "source",
      Target = "target",
      Value  = "value",
      NodeID = "name",
      Nodesize = "nodesize",
      Group = "group",
      height = "650px",
      width  = "100%",
      linkDistance = JS("function(d){ return 200 - 150*d.value; }"),
      linkWidth    = JS("function(d){ return 2 + 5*d.value; }"),
      radiusCalculation = JS("Math.sqrt(d.nodesize)+6"),
      colourScale = JS("d3.scaleOrdinal()
        .domain(['Presentation','Domain'])
        .range(['#8fc4ec','#004C84']);"), # set colors for the nodes (hex codes)
      charge = -120,
      linkColour = "#669", # color for the links
      opacity = 0.9,
      opacityNoHover = 0.5,   
      zoom = TRUE,
      bounded = TRUE,
      clickAction = MyClickScript
    ) %>%
      htmlwidgets::onRender("
      function(el, x) {
        d3.select(el).selectAll('g.node text')
          .text(function(d) {
            return d.group === 'Domain' ? d.name : '';
          })
          .attr('x', 0)
          .attr('y', 0)
          .attr('text-anchor', 'middle')
          .attr('dy', '0.35em')  
          .attr('dx', '-0.2em')            
          .style('font-size', '14px')
          .style('font-family', 'Arial')
          .style('font-weight', '600')
          .style('fill', 'white')
          .style('opacity', 1)
          .style('pointer-events', 'none');
      }
    ")
  })
}

shinyApp(ui, server)
