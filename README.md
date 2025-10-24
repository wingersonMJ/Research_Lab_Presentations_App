# Visualization App for Lab Conference Presentations

**Link:** https://wingersonmj.shinyapps.io/017_lab_papers_app/  

I developed an interactive Shiny application to visualize the research presentations our lab will be showcasing at an upcoming 
conference on adolescent sport-related concussion. The app displays the relationships between our presentations and the key research 
domains we study, such as exercise, sleep, and psychosocial outcomes. Using a force network graph, each domain appears as a large 
labeled node and each presentation as a smaller unlabeled one, with the distance between them representing how closely the 
presentation aligns with each domain.  

The tool was designed to make our work more engaging and distinctive for conference attendees, who largely consist of the same group 
each year. Users can drag nodes to reshape the network, click on presentations to view their title and authors, and select or 
deselect domains to filter which presentations appear. The data are embedded within the app, but in the future, I hope to allow 
users to upload their own datasets to generate custom visualizations.  

This app demonstrates how interactive data visualization can enhance understanding and engagement with research. While currently 
limited by technical constraints in the networkD3 package (preventing hover-based labels), it represents a foundation for larger, 
more flexible visual tools. In the long term, I aim to expand this concept to include my full body of research and explore 
applications for visualizing clinical data to support decision-making in rehabilitation contexts.  
