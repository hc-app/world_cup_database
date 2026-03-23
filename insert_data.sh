#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# //////////////////////////////////////////////////////////////////////////////////
# Insert the data into the 'teams' table
cat games.csv | grep -v 'year,round,winner,opponent,winner_goals,opponent_goals' |
while IFS=',' read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  
  # Query teams table for the winner name
  TEAM=$($PSQL "SELECT name FROM teams WHERE name='$WINNER';")

  # Insert winner team name to the table
  if [[ -z $TEAM ]]
  then
    INSERT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER');")
  fi

  # Query teams table for the oppponent team name
  TEAM=$($PSQL "SELECT name FROM teams WHERE name='$OPPONENT';")

  # Insert opponent team name to the table
  if [[ -z $TEAM ]]
  then
    INSERT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT');")
  fi

done

# //////////////////////////////////////////////////////////////////////////////////

# Insert the data into the 'games' table
cat games.csv | grep -v 'year,round,winner,opponent,winner_goals,opponent_goals' | 
while IFS=',' read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS; 
do

  WINNER=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
  OPPONENT=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")

  if [[ -n $WINNER && $OPPONENT ]]
  then
    $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals)
    VALUES($YEAR, '$ROUND', $WINNER, $OPPONENT, $WINNER_GOALS, $OPPONENT_GOALS);"
  fi

done

# //////////////////////////////////////////////////////////////////////////////////
