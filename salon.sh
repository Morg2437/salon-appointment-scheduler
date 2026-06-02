#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~"
echo -e "\nWelcome to My Salon, how can I help you?"

MAIN_MENU() {
  # If an error / informational message is passed, display it.
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  # 1. Fetch and display the numbered list of services.
  AVAILABLE_SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id;")
  echo "$AVAILABLE_SERVICES" | while IFS="|" read SERVICE_ID NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # 2. Ask for input (using the exact variable name required)
  read SERVICE_ID_SELECTED
  
  # 3. Check if the selected services (id) exists in db
  SERVICE_CHECK=$($PSQL "SELECT name FROM services WHERE service_id='$SERVICE_ID_SELECTED';")
  if [[ -z $SERVICE_CHECK ]]
  then
    MAIN_MENU "I could not find that service. Please choose a service in the given inputs."
  else
    echo -e "\nYou selected a service: $SERVICE_ID_SELECTED"
    GET_CUSTOMER_INFO
  fi
}

GET_CUSTOMER_INFO() {
  # 1. Prompt for phone number using the required variable name
  echo -e "\nWhat's your phone number/"
  read CUSTOMER_PHONE

  # 2. Check if they are an existing customer
  CUSTOMER_NAME_DB=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';")

  # 3. Not found
  if [[ -z $CUSTOMER_NAME_DB ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME

    INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE');")
  
  # Customer exists
  else
    CUSTOMER_NAME=$CUSTOMER_NAME_DB
  fi
  echo -e "\nWhat time would you like your $SERVICE_NAME_SELECTED, $CUSTOMER_NAME?"
  read SERVICE_TIME

  # 1. Fetch the customer_id for the phone number provided
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")

  # 2. Insert the appointment row linkng customer_id and service_id_selected
  INSERT_CUSTOMER_APPOINTMENT=$($PSQL "INSERT INTO appointments(time, customer_id, service_id) VALUES('$SERVICE_TIME','$CUSTOMER_ID','$SERVICE_ID_SELECTED')";)

  echo -e "\nI have put you down for a $SERVICE_CHECK at $SERVICE_TIME, $CUSTOMER_NAME."
}


MAIN_MENU


