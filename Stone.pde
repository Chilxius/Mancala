//These are the individual playing pieces. Stone is
// an abstract class that defines how all stones behave.
// Each child class has different appearance and sound,
// which is determined by the child class's name.

//The fact that these are all static and have to be passed
// the Mancala game twice has to do with sound and getting
// reflection to work. All items from Mancala have to be
// accessed through 'game'.

//To create a new Stone type:
// Add a new subclass below, following the same format
// Add four files: name1.png, name2.png, name1.mp3, name2,mp3

static abstract class Stone
{
  Mancala game;
  float xPos, yPos;
  float destX, destY;
  float xSpd, ySpd;
  float xAcc, yAcc;
  boolean moving;
  float size;
  int pitIndex;
  PImage image, overlay;
  SoundFile sound1, sound2;
  color tintColor;
  
  PApplet parent;
  
  Stone( Mancala g, PApplet p, int index )
  {
    game = g;
    size = game.stoneSize;
    pitIndex = index;
    game.setPositionInPit( this, pitIndex );
    tintColor = game.randomColor();
    loadAssets(p);
    if( pitIndex >= 0 )
      game.hud.pitScores[pitIndex]++;
  }
  
  public void drawStone()
  {
    game.tint(tintColor); game.image(image,xPos,yPos);
    game.noTint();        game.image(overlay,xPos,yPos);
  }
  
  public void makeSound()
  {
    switch( int(game.random(2)) )
    {
      case 0: sound1.play(); break;
      case 1: sound2.play(); break;
    }
  }
  
  public void moveToDestination()
  {
    //Acceleration
    xSpd += xAcc;
    ySpd += yAcc;
    
    //Friction
    xSpd*=.9;
    ySpd*=.9;
    
    //Move
    xPos += xSpd;
    yPos += ySpd;
    
    //Arrived
    if( dist(xPos,yPos, destX,destY) < size/2 )
    {
      xSpd = ySpd = xAcc = yAcc = 0;
      moving = false;
    }
  }
  
  private void loadAssets(PApplet p)
  {
    String name = getTypeName();
    image   = game.loadImage(name+"1.png"); if(pitIndex==-1)image.resize(100,0);   else image.resize(game.stoneSize,0);
    overlay = game.loadImage(name+"2.png"); if(pitIndex==-1)overlay.resize(100,0); else overlay.resize(game.stoneSize,0);
    sound1 = new SoundFile(p, name+"1.mp3");
    sound2 = new SoundFile(p, name+"2.mp3");
  }
  
  //Move stone to top middle or bottom middle, based
  // on which player picked them up
  public void setHandDestination( int player )
  {
    destX = game.W/2;
    if( player == 1 )
      destY = game.H*0.2;
    else
      destY = game.H*0.8;
      
    beginMovement();
  }
  
  public void setDestination( int index )
  {
    if( index == 6 || index == 13 )
    {
      destX = game.random(game.pitX[index]-game.storeWidth/3, game.pitX[index]+game.storeWidth/3);
      destY = game.random(game.pitY[index]-game.storeHeight/3,game.pitY[index]+game.storeHeight/3);
    }
    else if( index >= 0 )
    {
      destX = game.random(game.pitX[index]-game.pitWidth/3, game.pitX[index]+game.pitWidth/3);
      destY = game.random(game.pitY[index]-game.pitHeight/3,game.pitY[index]+game.pitHeight/3);
    }
    beginMovement();
  }
  
  private void beginMovement()
  {
    float distance = dist( xPos, yPos, destX, destY );
    if( distance == 0 ) return;
    
    float deltaX = destX-xPos;
    float deltaY = destY-yPos;
    
    xAcc = (deltaX / distance) * game.stoneSpeed;
    yAcc = (deltaY / distance) * game.stoneSpeed;
    
    moving = true;
  }
  
  public String getTypeName()
  {
    return getClass().getSimpleName().toLowerCase();
  }
}

// Stone Subclasses //

public static class Slime extends Stone
{
  public Slime( Mancala g, PApplet p, int index )
  {
    super(g,p,index);
  }
}

public static class Gem extends Stone
{
  public Gem( Mancala g, PApplet p, int index )
  {
    super(g,p,index);
  }
}

public static class Note extends Stone
{
  public Note( Mancala g, PApplet p, int index )
  {
    super(g,p,index);
  }
}

public static class Dragon extends Stone
{
  public Dragon( Mancala g, PApplet p, int index )
  {
    super(g,p,index);
  }
}

public static class Potion extends Stone
{
  public Potion( Mancala g, PApplet p, int index )
  {
    super(g,p,index);
  }
}

public static class Cat extends Stone
{
  public Cat( Mancala g, PApplet p, int index )
  {
    super(g,p,index);
  }
}

public static class Alien extends Stone
{
  public Alien( Mancala g, PApplet p, int index )
  {
    super(g,p,index);
  }
}

public static class Cupcake extends Stone
{
  public Cupcake( Mancala g, PApplet p, int index )
  {
    super(g,p,index);
  }
}
