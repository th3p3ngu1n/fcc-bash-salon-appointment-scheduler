#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=salon --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

MAIN_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi
  echo -e "Welcome to My Salon, how can I help you?\n"
  SERVICES=$($PSQL "SELECT service_id, name FROM services;")
  echo "$SERVICES" | while read SERVICE_ID BAR SERVICE
  do
    echo -e "$SERVICE_ID) $SERVICE"
  done
  SELECT_SERVICE
}

SELECT_SERVICE() {
  read SERVICE_ID_SELECTED
  if [[ -z $SERVICE_ID_SELECTED ]]
  then
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
    echo "$SERVICE_NAME"
    if [[ -z $SERVICE_NAME ]]
    then
      MAIN_MENU "I could not find that service. What would you like today?"
    else
      echo -e "\nWhat's your phone number?"
      read CUSTOMER_PHONE
      if [[ -z $CUSTOMER_PHONE ]]
      then
        MAIN_MENU "That is not a vaild phone number."
      else
        CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
        if [[ -z $CUSTOMER_ID ]]
        then
          echo -e "I don't have a record for that phone number, what's your name?"
          read CUSTOMER_NAME
          if [[ -z $CUSTOMER_NAME ]]
          then
            MAIN_MENU "That is not a valid customer name. What would you like today?"
          else
            INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers (name,phone) VALUES ('$CUSTOMER_NAME','$CUSTOMER_PHONE')")
            CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
          fi
        else
          CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id=$CUSTOMER_ID")
        fi
        echo -e "What time would you like your$SERVICE_NAME,$CUSTOMER_NAME?"
        read SERVICE_TIME
        if [[ -z $SERVICE_TIME ]]
        then
          MAIN_MENU "That is not a valid service time. What would you like today?"
        else
          APPOINTMENT_INSERT_RESULT=$($PSQL "INSERT INTO appointments (customer_id,service_id,time) VALUES ($CUSTOMER_ID,$SERVICE_ID_SELECTED,'$SERVICE_TIME')")
          echo -e "I have put you down for a$SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
        fi
      fi
    fi
  fi
}

MAIN_MENU