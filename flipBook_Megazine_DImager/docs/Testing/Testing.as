package  {
	
	import flash.display.MovieClip;
	
	import com.fernans.ANE.obekPlugin.obekPlugin;
	import flash.events.Event;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import fl.controls.CheckBox;
	import flash.geom.ColorTransform;
	
	import flash.media.Camera;
    import flash.media.Video;
	
	public class Testing extends MovieClip {
		
		var ob:obekPlugin;
		var imagen:Bitmap;
		var camara:Camera;
		var video:Video;
		
		var masking:Boolean=false;
		var depth:Boolean=false;
		
		var framesShowingGesture:Number=0;
		
		public function Testing() {
			// constructor code
			ob = new obekPlugin();
			ob.init();
			
			ob.setMaxCandidates(2);
			ob.setMaxPlayers(1);
			
			// GUI Gesture Pack
			ob.enableGesture("rightSwipeRight");
			ob.enableGesture("rightSwipeLeft");
			ob.enableGesture("rightSwipeUp");
			ob.enableGesture("rightSwipeDown");
			ob.enableGesture("rightSelect");
			
			ob.enableGesture("leftSwipeRight");
			ob.enableGesture("leftSwipeLeft");
			ob.enableGesture("leftSwipeUp");
			ob.enableGesture("leftSwipeDown");
			ob.enableGesture("leftSelect");
			
			
			// Basic gesture Pack
			ob.enableGesture("jumpUp");
			ob.enableGesture("sideJumpRight");
			ob.enableGesture("sideJumpLeft");
			
			ob.enableGesture("rightClick");
			ob.enableGesture("rightFrontPunch");
			ob.enableGesture("dodgeRight");
			ob.enableGesture("dodgeRightRecover");
			
			ob.enableGesture("leftClick");
			ob.enableGesture("leftFrontPunch");
			ob.enableGesture("dodgeLeft");
			ob.enableGesture("dodgeLeftRecover");
			
			
			this.addEventListener(Event.CLOSING, appClosing, false, 0, true);
			this.addEventListener(Event.ADDED_TO_STAGE, onInit);
			
			video = new Video(640, 480);
            camara = Camera.getCamera();
            camara.setMode(640, 480, 30);
			video.scaleX=-1;
			video.x+=video.width;
            video.attachCamera(camara);
            addChild(video);
			
			imagen=new Bitmap();
			imagen.scaleX=4;
			imagen.scaleY=4;
			this.addChild(imagen);
			
			//video.mask=imagen;
			
		}
		
		public function onInit(e:Event) {
			stage.addEventListener(KeyboardEvent.KEY_DOWN, key);
			this.addEventListener(Event.ENTER_FRAME, frame);
			
			bocadillo.visible=false;
			this.setChildIndex(bocadillo,this.numChildren-1);
		}
		
		public function appClosing(e:Event) {
			ob.dispose();
		}
		
		public function ttrace(s:Object) {
			trace(s);
			output.appendText(s.toString());
			output.appendText("\n");
		}
		
		public function key(e:KeyboardEvent) {
			if (e.keyCode==Keyboard.A) {
				//ttrace("ob.isReady");
				//ttrace(ob.isReady());
				//ttrace("ob.isAlive");
				//ttrace(ob.isAlive());
				//ttrace("ob.processNextImage");
				//ttrace(ob.processNextImage(false));
				//ttrace("ob.getFramenum");
				//ttrace(ob.getFramenum());
			}
			
			if (e.keyCode==Keyboard.M) {
				// swap mask mode
				masking=!masking;
				if (masking) {
					video.mask=imagen;
				} else {
					video.mask=null;
				}
			}
			
			if (e.keyCode==Keyboard.SPACE) {
				// swap depth/bright image showing
				depth=!depth;
			}
		}
		
		public function frame(e:Event) {
			if (ob.isAlive()) {
				ob.processNextImage();
				ob.log("FRAME "+ob.getFramenum().toString());
				candidates.text=ob.getNumOfCandidates().toString();
				players.text=ob.getNumOfPlayers().toString();
				
				var b:BitmapData=null
				//b=ob.copyRawImage((chColor as fl.controls.CheckBox).selected,b);
				//if (b!=null) imagen.bitmapData=b.clone();
				

				if (ob.getNumOfCandidates()>0) {
					b=ob.copyCandidateMask(0);
					if (b!=null) imagen.bitmapData=b.clone();
					imagen.visible=true;
				} else {
					b=ob.copyRawImage(!depth,b);
					if (b!=null) imagen.bitmapData=b.clone();
				}
				
				
				// gestures
				if (ob.hasMoreGestures()) {
					gestures.text=">";
					ob.popNextGesture();
					gestures.text=ob.getGesturePlayerId().toString();
					gesturesName.text=ob.getGestureName();
					framesShowingGesture=25;
					ob.releaseGesture();
				} //else gestures.text="-";  // keep visible last gesture
				
				if (framesShowingGesture>0) {
					framesShowingGesture--; // count down frames
					if (framesShowingGesture==0) { // hide last gesture
						gestures.text="-";
						gesturesName.text="-"
					}
				}
				
				// skeletons
				if (ob.getNumOfPlayers()>0) {
					ob.getSkeleton(0);
					var pos:Object=ob.getJointPosition(0,ob.JointID_head,false);
					if (pos!=null) {
						jointPos.text="Head Pos: "+pos.x+", "+pos.y+", "+pos.z;
						bocadillo.x=imagen.width-(pos.x*imagen.scaleX);
						bocadillo.y=pos.y*imagen.scaleY;
						bocadillo.visible=true;
					} else {
						jointPos.text="No Joint";
						bocadillo.visible=false;
					}
				} else bocadillo.visible=false;
				
			}
		}
		
	}
	
}
