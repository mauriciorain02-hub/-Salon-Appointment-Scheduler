#!/bin/bash


PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"



SHOW_SERVICES(){
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi
  AVAILABLE_SERVICES=$($PSQL "SELECT service_id, name FROM services");
  if [[ -z $AVAILABLE_SERVICES ]]
  then
    echo "No services"
    else
      echo "$AVAILABLE_SERVICES" | while IFS="|" read SERVICE_ID NAME
      do
        echo "$SERVICE_ID) $NAME"
      done
      read SERVICE_ID_SELECTED
      SERVICE_SECTION $SERVICE_ID_SELECTED
      
  fi
}

SERVICE_SECTION(){
  SERVICE_ID_SELECTED=$1
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
    then 
    SHOW_SERVICES "I could not find that service. What would you like today?"
    else
    SERVICE_SELECTED=$($PSQL "SELECT*FROM services WHERE service_id=$1")
    if [[ -z $SERVICE_SELECTED ]]
    then
      SHOW_SERVICES "I could not find that service. What would you like today?"
      else
      echo -e "\nWhat's your phone number?"
      read CUSTOMER_PHONE
      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
      #if customer doesn't exist
      if [[ -z $CUSTOMER_NAME ]]
      then
        #get new customer name
        echo -e "\nWhat's your name?"
        read CUSTOMER_NAME
        #insert new customer
        INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
      fi
      # get customer_id
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
      echo -e "\nWhat time would you like your cut, Fabio?"
      read SERVICE_TIME
      #Insert
      INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ($CUSTOMER_ID,$SERVICE_ID_SELECTED,'$SERVICE_TIME')")
      # get service info
      SERVICE_INFO=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
      echo "I have put you down for a $SERVICE_INFO at $SERVICE_TIME, $CUSTOMER_NAME."
    fi
  fi
}

SHOW_SERVICES