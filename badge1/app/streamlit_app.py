# Import python packages
import streamlit as st
from snowflake.snowpark.context import get_active_session

# Write directly to the app
st.title(":apple: Uncle Yer's Fruit Details :apple:")
st.write(
  """ Enter Fruit name and fruit depth code below.
  
  """
)

# Get the current credentials
session = get_active_session()


fn = st.text_input('Fruit Name: ')
rdc = st.selectbox('Root Depth:', ('S','M','D'))

if st.button('Submit'):
    # st.write(f'Fruit Name Entered is '+ fn)
    # st.write(f'Root Depth Code chosen is '+ rdc)
    
    # sql_insert = 'insert into garden_plants.fruits.fruits_details select \''+fn+'\', \''+rdc+'\''
    sql_insert = f"insert into garden_plants.fruits.fruits_details select '{fn}','{rdc}'"
    result = session.sql(sql_insert)
    st.write(result)
 
