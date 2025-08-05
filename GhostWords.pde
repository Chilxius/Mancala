//These are the words that pop up and quickly
// fade away. Used for stealing and getting
// a free turn.

class GhostWords
{
  String string = "";
  int timer = 0;
  
  public void setGhostWords( String s )
  {
    string = s;
    timer = 100;
  }
  
  public void showGhostWords()
  {
    fill(100,50,100,timer*4);
    textSize(W/15+(50-timer));
    text(string, W/2, H/2);
    timer--;
  }
}
