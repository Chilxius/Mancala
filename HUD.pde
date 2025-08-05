//Draws the text describing data: whose turn
// is it, how many stones are in each pit, etc.

class HUD
{
  int pitScores[] = new int[14];
  int textDelay = 0;
  
  GhostWords ghostWords = new GhostWords();
  
  public void drawHUD()
  {
    drawText();
    if( ghostWords.timer > 0 && gameState != GameState.END )
      ghostWords.showGhostWords();
  }
  
  private void drawText()
  {
    //Turn Indicator
    textSize(W/30);
    if( gameState == GameState.CHOOSING )
    {
      if( playerTurn == 0 ) { fill(200,0,0); text("Choose Red Player's Pieces",W/2,H/20); }
      if( playerTurn == 1 ) { fill(0,0,200); text("Choose Blue Player's Pieces",W/2,H/20); }
    }
    else if( winner == -1 )
    {
      if( playerTurn == 0 ) { fill(200,0,0); text("Red Player's Turn",W/2,H/20); }
      if( playerTurn == 1 ) { fill(0,0,200); text("Blue Player's Turn",W/2,H/20); }
    }
    else //end of game text
    {
      int redScore = hud.pitScores[6];
      int blueScore = hud.pitScores[13];
      if     ( redScore > blueScore ){fill(200,0,0);text("Red Player Wins!",W/2,H/20);}
      else if( redScore < blueScore ){fill(0,0,200);text("Blue Player Wins!",W/2,H/20);}
      else                           {fill(200,0,200);text("It's a Tie!",W/2,H/20);}
      
      fill(0,0,200); text( blueScore, pitX[13], pitY[13] );
      fill(200,0,0); text( redScore, pitX[6], pitY[6] );
    }
      
    int activePit = mouseOverPit();
    
    if( gameState != GameState.CHOOSING && activePit != -1 && winner == -1 )
    {
      text(pitScores[activePit],pitX[activePit],pitY[activePit]);
    }
  }
}
