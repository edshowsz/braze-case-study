# Braze's Analytics Consultant Case Study


### Case 

Mark has reached out for help in preparing their upcoming QBR focused on different brands. This
will be a crucial moment in this renewal cycle to present insights ahead of those negotiations.

You have pulled the raw event dataset for data from our datalake to prepare yourself to work, which is
provided to you as part of this exercise.

Mark has expressed a need to see their Messaging Performance and Purchase Revenue over the given time period. 

As the data expert, you’ll be providing support and analysis on these respects and providing insights that will be presented.

Please create a short presentation (5-7 slides max) and prepare to advise the client on
- What insights you’ve seen in your dataset?
- What issues you’ve noticed in their data in Braze? What would you recommend to remedy?
- How you manipulated the data create your insights?

In addition, please prepare 1 slide to present on your process for manipulating data including:
 - Tools used
 - Manipulation process to get to final results
 - Important Considerations

For reference, here is a link to our messaging events documentation, which can provide you with
more details on the properties contained in this dataset and what activities they correspond to. Here
is also a link to our metrics glossary to help customers understand the performance of their activities.


### Results

* [Google slides presentation](https://docs.google.com/presentation/d/10peIBTTjJ9RzhTPdS7ZkrJO4KaNTaV-jRrZgU2Z0yS4/edit?slide=id.g3a57c93427a_1_29#slide=id.g3a57c93427a_1_29)

* [Slides Calculations Reference](https://docs.google.com/spreadsheets/d/1WtGELamzTIVNtmC46bCU4wcEXv775GtnJwXeraWoO7k/edit?gid=488323593#gid=488323593)


### How to run locally this repository?

1. Clone it to your machine
<br>
2. install [python's uv](https://docs.astral.sh/uv/getting-started/installation/) to package management
<br>
3. run `uv sync` to install the necessary packages
<br>
4. Download the datalake to your machine, we don't have it here because the size limit of the file, you'll need to ask to someone who have it :) 
<br>
5. Put the datalake zipped file on the root of this project
<br>
6. If the name of the zipped file is not 'DUMMY DATALAKE.zip' you'll need to change the DATALAKE_ZIP_PATH parameter on main file or rename the file to 'DUMMY DATALAKE.zip'
<br>
7. run `python main.py`
<br>
8. It will create a "braze.db" file in the root of the project, stream the data into it, run de dbt models and sync some data to google sheets (the link to it is under the results section)

The service account file only access to the google sheets, soo unfortunally its not possible to mess with my gcloud projects ok? 




