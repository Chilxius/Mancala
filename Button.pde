//This class is for the Buttons used for
// choosing the types of stones for the game.

class Button
{
  float xPos, yPos;
  Stone stone;
  
  Button( float x, float y, Stone s )
  {
    xPos = x;
    yPos = y;
    stone = s;
    attachStone(stone);
  }
  
  public void drawButton()
  {
    push();
    if( playerTurn == 0 ) stroke( 200,0,0 );
    if( playerTurn == 1 ) stroke( 0,0,200 );
    strokeWeight(5);
    fill(150);
    circle( xPos, yPos, 150 );
    stone.drawStone();
    pop();
  }
  
  private void attachStone( Stone s )
  {
    s.pitIndex = -1; //Stone does not exist in any of the pits
    s.xPos = xPos;
    s.yPos = yPos;
  }
  
  public boolean underMouse()
  {
    return dist( mouseX, mouseY, xPos, yPos ) < 75;
  }
}
