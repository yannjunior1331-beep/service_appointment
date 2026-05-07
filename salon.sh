#! /bin/bash

# connecting to my datatabase using PSQL variable
PSQL="psql --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

echo -e "\n ~~~~~~  21_SOFTS_SALON  ~~~~~ \n"

MAIN_MENU (){
  if [[ $1 ]]
  then
    echo $1
  else
      echo -e "How Can I help Today\n"
  fi
  
  echo "$($PSQL "SELECT * FROM services")" | sed  's/|/) /'
  
}
MAIN_MENU

SAVE_USER (){
  echo -e "\nWhat is your phone number\n"
  read CUSTOMER_PHONE
  USER_EXIST=$($PSQL "SELECT phone FROM customers WHERE phone='$CUSTOMER_PHONE'")
  
  if [[ -z $USER_EXIST ]]
  then
     echo -e "\nI don't have a record for that phone number, what's your name?"
     read CUSTOMER_NAME
     echo -e "\nWhat time would you like your service, $CUSTOMER_NAME"
     read SERVICE_TIME
     SAVE_USER_INFO=$($PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE','$CUSTOMER_NAME')")
     USER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
     SAVE_APPOINTMENT=$($PSQL "INSERT INTO appointments(service_id,customer_id,time) VALUES($1,$USER_ID,'$SERVICE_TIME')")
     SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$1")
     echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME.\n"
  else
       CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
       USER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
       echo -e "\nWhat time would you like your service, $CUSTOMER_NAME"
       read SERVICE_TIME
       SAVE_APPOINTMENT=$($PSQL "INSERT INTO appointments(service_id,customer_id,time) VALUES($1,$USER_ID,'$SERVICE_TIME')")
       SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$1")
       echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME.\n"
  fi

}


read SERVICE_ID_SELECTED
SERVICE_ID_RESULT=$($PSQL "SELECT * FROM services WHERE service_id=$SERVICE_ID_SELECTED")
if [[ -z $SERVICE_ID_RESULT ]]
then
  echo -e "\n"
  MAIN_MENU "I could not find that services"
else
  SAVE_USER $SERVICE_ID_SELECTED
fi
