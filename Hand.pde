//This class is for handling stones that are in transit

class Hand
{
  ArrayList<Stone> stonesInHand = new ArrayList<Stone>();
  int sourcePit = -1;
  int targetPit;
  
  //Add every stone of the given index to the hand
  public void addStonesToHand( int index )
  {
    if( wrongPlayer(index) && !steal ) return;
    
    sourcePit = index;
    for(Stone s: stones)
      if(s.pitIndex == index)
        addToHand( s );
        
    //Check if any stones were gathered
    if( stonesInHand.size() > 0 )
      gameState = GameState.GATHERING;
    else
      sourcePit = -1;
  }
  
  private void addToHand( Stone s )
  {
    hud.pitScores[s.pitIndex]--;
    stonesInHand.add( s );
    s.setHandDestination( playerTurn );
  }
  
  //Returns false if not sowing anymore (stones empty)
  public boolean sowing()
  {
    if( stonesInHand.size() == 0 ) //Finished
    {
      sourcePit = -1;
      if( steal )
      {
        steal = false;
        if( winner >= 0 )
          gameState = GameState.END;
        return false;
      }
      if( (targetPit == 6 && playerTurn == 0) || (targetPit == 13 && playerTurn == 1) )
        extraTurn = true;
      else if( hud.pitScores[targetPit] == 1 && onOwnSide(targetPit) && hud.pitScores[oppositePit(targetPit)] > 0 ) //final stone landed in empty pit
        steal = true;
      
      //Text Updates
      if(extraTurn) hud.ghostWords.setGhostWords("Take Another Turn!");
      if(steal)     hud.ghostWords.setGhostWords("Steal!");
      
      return false;
    }
    
    if( !stonesInHand.get(0).moving )
    {
      if(steal)
      {
        if(playerTurn == 0) targetPit = 6;
        if(playerTurn == 1) targetPit = 13;
      }
      else
      {
        targetPit = (++targetPit) % 14;
        if(playerTurn == 0 && targetPit == 13) targetPit = 0;
        if(playerTurn == 1 && targetPit == 6 ) targetPit = 7;
      }
      stonesInHand.get(0).setDestination(targetPit);
    }
    else
    {
      stonesInHand.get(0).moveToDestination();
      if( !stonesInHand.get(0).moving )
      {
        hud.pitScores[targetPit]++;
        stonesInHand.get(0).pitIndex = targetPit;
        stonesInHand.get(0).makeSound();
        stonesInHand.remove(0);
      }
    }
    
    return true;
  }
  
  private boolean onOwnSide( int i )
  {
    return (playerTurn == 0 && i < 6) || (playerTurn == 1 && i > 6);
  }
}
