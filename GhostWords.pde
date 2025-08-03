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
