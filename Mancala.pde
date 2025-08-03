//Mancala

import java.lang.reflect.Constructor;
import java.util.Collections;
import processing.sound.*;

//Variables for changing display based on screen size
float W, H;
int stoneSize = 30;

//Position Data
float pitWidth, pitHeight;
float storeWidth, storeHeight;
//For pits and stores, starting from lower left pit
float pitX[] = new float[14];
float pitY[] = new float[14];

//Game Data
GameState gameState = GameState.CHOOSING;
int playerTurn = 0;
boolean extraTurn = false;
boolean steal = false;
int winner = -1;
PImage tablePic;

//Button Data
ArrayList<Button> buttons = new ArrayList<Button>();

//Stone data
ArrayList<Stone> stones = new ArrayList<Stone>();
float stoneSpeed = 3;

//Hand Data
Hand hand = new Hand();

//HUD Data
HUD hud = new HUD();

void setup()
{
  fullScreen();
  //size(1500,800);
  W = width;
  H = height;
  assignDrawingData();
  
  textAlign(CENTER,CENTER);
  imageMode(CENTER);
  rectMode(CENTER);
  noStroke();
  textFont( createFont("Tendang.ttf",36) );
  tablePic = loadImage("table.jpg"); tablePic.resize(int(W),0);
  
  createButtons();
}

void draw()
{
  drawBoard();
  
  if( gameState != GameState.END )
    runGame();
  
  hud.drawHUD();
}

void drawBoard()
{
  //Table
  //background(50,100,0);
  image(tablePic,W/2,H/2);
  
  if( gameState == GameState.CHOOSING )
  {
    drawStoneTypeButtons();
    return;
  }
  
  //Board
  fill(170,150,110);
  rect(W/2, H/2+W/3/20, W*0.95, W/3, 20);
  fill(190,170,130);
  rect(W/2, H/2, W*0.95, W/3, 20);
  
  //Pits and Stores
  for(int i = 0; i < 14; i++)
  {
    fill(170,150,110);
    if( i == 6 || i == 13 )
      rect(pitX[i], pitY[i], storeWidth, storeHeight, 10 );
    else
      rect(pitX[i], pitY[i], pitWidth, pitHeight, 10 );
    
    fill(150,130,90);
    if( i == 6 || i == 13 )
      rect(pitX[i], pitY[i]+(storeHeight/32), storeWidth, storeHeight*(15.0/16.0), 10 );
    else
      rect(pitX[i], pitY[i]+pitHeight/16, pitWidth, pitHeight*7/8, 10 );
  }
  
  //Stones
  for(Stone s: stones)
    s.drawStone();
}

void runGame()
{
  switch(gameState)
  {
    case CHOOSING: //Selecting stone types
      
      break;
    case WAITING:
      highlightPit( mouseOverPit() );
      break;
    case GATHERING:
      for(Stone s: hand.stonesInHand) //Move every stone in hand
        if(s.moving)
          s.moveToDestination();
      for(Stone s: hand.stonesInHand) //Continue if still moving
        if(s.moving)
          return;
      hand.targetPit = hand.sourcePit;
      gameState = GameState.SOWING; //Begin sowing if done
      break;
    case SOWING:
      if( !hand.sowing() )
      {
        if( gameState == GameState.END ) return;
        checkEndOfGame();
        
        if(steal && hud.pitScores[oppositePit(hand.targetPit)] > 0) //steal triggered and stones to steal
        {
          gameState = GameState.GATHERING;
          hand.addStonesToHand(hand.targetPit);
          hand.addStonesToHand(oppositePit(hand.targetPit));
          break;
        }
        else if( winner >= 0 )
        {
          steal = true;
          gameState = GameState.GATHERING;
          playerTurn = (++playerTurn)%2;
          for( int i = 7*winner; i < 6+7*winner; i++ )
            hand.addStonesToHand(oppositePit(i));
          break;
        }
        
        if(!extraTurn)
          playerTurn = (playerTurn+1)%2;
        else
          extraTurn = false;

        gameState = GameState.WAITING;
      }
      break;
  }
}

int oppositePit( int index )
{
  switch(index)
  {
    case 0: return 12; case 12: return 0;
    case 1: return 11; case 11: return 1;
    case 2: return 10; case 10: return 2;
    case 3: return 9;  case 9: return 3;
    case 4: return 8;  case 8: return 4;
    case 5: return 7;  case 7: return 5;

    default: return 0;
  }
}

void checkEndOfGame()
{
  if( hud.pitScores[0]+hud.pitScores[1]+hud.pitScores[2]+hud.pitScores[ 3]+hud.pitScores[ 4]+hud.pitScores[ 5] == 0 )
    winner = 0;
  if( hud.pitScores[7]+hud.pitScores[8]+hud.pitScores[9]+hud.pitScores[10]+hud.pitScores[11]+hud.pitScores[12] == 0 )
    winner = 1;
}

void drawStoneTypeButtons()
{
  for( Button b: buttons )
    b.drawButton();
}

void highlightPit( int index )
{
  if( index < 0 || index == 6 || index > 12 ) return; //out of bounds or store
  if( wrongPlayer( index ) ) return;
  
  push();
  if( playerTurn == 0 ) stroke( 200, 0, 0 );
  if( playerTurn == 1 ) stroke( 0, 0, 200 );
  strokeWeight(5);
  noFill();
  rect( pitX[index], pitY[index], pitWidth, pitHeight, 10 );
  pop();
}

//Picks a random position in the pit/store
// based on the index i.
void setPositionInPit( Stone s, int i )
{
  if( i == 6 || i == 13 )
  {
    s.xPos = random(pitX[i]-storeWidth/3,pitX[i]+storeWidth/3);
    s.yPos = random(pitY[i]-storeHeight/3,pitY[i]+storeHeight/3);
  }
  else if( i >= 0 )
  {
    s.xPos = random(pitX[i]-pitWidth/3,pitX[i]+pitWidth/3);
    s.yPos = random(pitY[i]-pitHeight/3,pitY[i]+pitHeight/3);
  }
}

int mouseOverPit()
{
  for( int i = 0; i < 14; i++ )
  {
    float w = pitWidth;
    float h = pitHeight;
    if( i == 6 || i == 13 )
    {
      w = storeWidth;
      h = storeHeight;
    }
    if( mouseX > pitX[i]-w/2 && mouseX < pitX[i]+w/2 && mouseY > pitY[i]-h/2 && mouseY < pitY[i]+h/2 )
      return i;
  }
  
  return -1;
}

boolean wrongPlayer( int index )
{
  if( playerTurn == 0 && index > 5 ) return true; //wrong player's side
  if( playerTurn == 1 && index < 7 ) return true; //wrong player's side
  return false;
}

color randomColor()
{
  return color( random(255), random(255), random(255) );
  //return color( random(100,200), random(100,200), random(100,200) );
}

//Chat GPT taught me some fun tricks for this one
//Try/Catch required to use reflection
void createStones(Class<? extends Stone> type) 
{
  try
  {
    Constructor<? extends Stone> ctor = type.getConstructor(Mancala.class, PApplet.class, int.class);
  
    for (int i = 0; i < 6; i++) 
    {
      stones.add( ctor.newInstance(this,this, i+playerTurn*7) );
      stones.add( ctor.newInstance(this,this, i+playerTurn*7) );
      stones.add( ctor.newInstance(this,this, i+playerTurn*7) );
      stones.add( ctor.newInstance(this,this, i+playerTurn*7) );
    }
    
    stones.get( stones.size()-1 ).makeSound();
    
    //Switch to next payer or begin game
    playerTurn = (playerTurn+1)%2;
    if(playerTurn==0)
    {
      Collections.shuffle(stones);
      gameState = GameState.WAITING;
    }
  }
  catch( Exception e )
  {
    e.printStackTrace();
  }
}

void createButtons()
{
  buttons.add( new Button( W/5,   H/3,   new Gem(this,this,-1) ) );
  buttons.add( new Button( W*2/5, H/4,   new Potion(this,this,-1) ) );
  buttons.add( new Button( W*3/5, H/4,   new Alien(this,this,-1) ) );
  buttons.add( new Button( W*4/5, H/3,   new Note(this,this,-1) ) );
  buttons.add( new Button( W/5,   H*2/3, new Slime(this,this,-1) ) );
  buttons.add( new Button( W*2/5, H*3/4, new Cat(this,this,-1) ) );
  buttons.add( new Button( W*3/5, H*3/4, new Cupcake(this,this,-1) ) );
  buttons.add( new Button( W*4/5, H*2/3, new Dragon(this,this,-1) ) );
}

void assignDrawingData()
{
  pitWidth = W/10;
  pitHeight = W*0.9/10;
  storeWidth = W*0.09;
  storeHeight = W/4;
  
  //Bottom pits
  pitX[0]=W/18*4;
  pitY[0]=H*5/8;
  pitX[1]=W/18*6;
  pitY[1]=H*5/8;
  pitX[2]=W/18*8;
  pitY[2]=H*5/8;
  pitX[3]=W/18*10;
  pitY[3]=H*5/8;
  pitX[4]=W/18*12;
  pitY[4]=H*5/8;
  pitX[5]=W/18*14;
  pitY[5]=H*5/8;
  //Right store
  pitX[6]=W/18*16;
  pitY[6]=H/2;
  //Top pits
  pitX[7]=W/18*14;
  pitY[7]=H*3/8;
  pitX[8]=W/18*12;
  pitY[8]=H*3/8;
  pitX[9]=W/18*10;
  pitY[9]=H*3/8;
  pitX[10]=W/18*8;
  pitY[10]=H*3/8;
  pitX[11]=W/18*6;
  pitY[11]=H*3/8;
  pitX[12]=W/18*4;
  pitY[12]=H*3/8;
  //Left store
  pitX[13]=W/18*2;
  pitY[13]=H/2;
}

public enum GameState
{
  CHOOSING,
  WAITING, GATHERING, SOWING, END
}

void mousePressed()
{
  switch( gameState )
  {
    case CHOOSING:
      for( Button b: buttons )
        if( b.underMouse() )
          createStones( b.stone.getClass() );
      break;
    case WAITING:
      hand.addStonesToHand( mouseOverPit() );
      break;
  }
}
