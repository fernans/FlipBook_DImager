package  {
	
	import flash.display.MovieClip;
	import flash.system.fscommand;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.events.TimerEvent;
	import flash.events.KeyboardEvent;
	import flash.media.Camera;
	import flash.media.Video;
	import flash.geom.Point;
	import flash.utils.Timer;
	import flash.net.SharedObject;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.net.URLRequest;
	import flash.net.URLLoader;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	import flash.ui.Keyboard;
	import flash.ui.Mouse;
	import flash.display.StageDisplayState;
	import flash.display.StageScaleMode;
	import flash.geom.Matrix;
	import flash.display.BitmapData;
	import flash.display.Bitmap;
	import com.greensock.TweenNano;
	
	import com.as3nui.nativeExtensions.air.kinect.*;
	import com.as3nui.nativeExtensions.air.kinect.events.*;
	import com.as3nui.nativeExtensions.air.kinect.events.UserEvent;
	import com.as3nui.nativeExtensions.air.kinect.data.User;
	import com.as3nui.nativeExtensions.air.kinect.data.SkeletonBone;
	import com.as3nui.nativeExtensions.air.kinect.data.SkeletonJoint;
	
	import com.tonybeltramelli.airkinect.*;
	import com.tonybeltramelli.airkinect.userAction.event.KinectGestureEvent;
	import com.tonybeltramelli.airkinect.userAction.gesture.*;
	import com.tonybeltramelli.airkinect.userAction.gesture.settings.part.GesturePart;
	
	
	public class FotosHaz extends MovieClip {
		
		private var resetTime:Number=-1;
		private var mediaList:Array=new Array();
		public var xmlLoader:URLLoader;
		
		private var coverTime:Number=1;
		private var coverTimer:Timer=null;
		
		// D-Imager
		//var ob:obekPlugin=null;
		// kinect
		private var device:Kinect=null;
		private var gestureManager:FGestureManager=null;
		//private var _actionManager=null;
		
		//var camera:MovieClip;
		
		
		public function FotosHaz() {
			// constructor code
			stop();
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event) {
			
			stage.addEventListener(KeyboardEvent.KEY_DOWN, this.keyb);
			//media.addEventListener(KeyboardEvent.KEY_DOWN, this.keyb);
		
			if (!flash.system.Capabilities.isDebugger) {
				stage.displayState = StageDisplayState.FULL_SCREEN_INTERACTIVE;
				//stage.scaleMode = StageScaleMode.EXACT_FIT;
				stage.scaleMode=flash.display.StageScaleMode.SHOW_ALL;
				Mouse.hide();
			}
			
			
			/*
			// D-Imager init
			this.addEventListener(Event.CLOSING, appClosing, false, 0, true);
			ob = new obekPlugin();
			try {
				ob.init();
				ob.log("obekPlugin Init");
				if (!ob.isAlive()) {
					// no real -live- camera
					ob.log("obekPlugin non real -live- camera");
					// try using camrec data
					ob.init(false,"camrec");
					if (!ob.isAlive()) {
						ob.log("no camrec");
						// no camrec data frames
						ob=null; // using no-camera (just simulation by mouse-click)
					}
				} else ob.log("obekPlugin isAlive");
			} catch (e:Error) {ob=null};
			if (ob!=null) {
				ob.log("Plugin Created");
				ob.log("Live: "+ob.isAlive());
				ob.setMaxCandidates(2);ob.log("setMaxCandidates(2)");
				ob.setMaxPlayers(1);ob.log("setMaxPlayers(1)");
				// GUI Gesture Pack
				ob.enableGesture("rightSwipeRight");ob.log("gesture rr");
				ob.enableGesture("rightSwipeLeft");ob.log("gesture rl");
				//ob.enableGesture("rightSwipeUp");
				//ob.enableGesture("rightSwipeDown");
				//ob.enableGesture("rightSelect");
				ob.enableGesture("leftSwipeRight");ob.log("gesture lr");
				ob.enableGesture("leftSwipeLeft");ob.log("gesture ll");
				//ob.enableGesture("leftSwipeUp");
				//ob.enableGesture("leftSwipeDown");
				//ob.enableGesture("leftSelect");
				ob.log("End Init");
			}
			//*/
			stage.addEventListener(Event.ENTER_FRAME, analisis); // analizar eventos D-Imager/Kinect/GestureLib
			
			//cargar configuracion (config.xml)
			xmlLoader = new URLLoader();
			xmlLoader.addEventListener(Event.COMPLETE,xmlLoad);
			xmlLoader.load(new URLRequest("config.xml"));

			//camera=new MovieClip();
			//camera.visible=false;
			//addChild(camera);
			
			// preparar Kinect
			iniciarKinect();
		}
		
		public function keyb(e:KeyboardEvent) { 
			if ((e.keyCode==Keyboard.ESCAPE)) {// && e.ctrlKey);
				stage.nativeWindow.close();
			}
			
			if (e.keyCode==Keyboard.RIGHT) media.nextPage();
			if (e.keyCode==Keyboard.LEFT) media.prevPage();
			
			if (e.keyCode==Keyboard.Q) this.playerEnters();
			if (e.keyCode==Keyboard.W) this.playerExits();
		
			/*
			if (e.keyCode==Keyboard.C) {
				trace("C");
				camera.visible=!camera.visible;
				trace(camera.visible);
			}
			//*/
		}
		
		/*
		public function appClosing(e:Event) {
			if (ob!=null) ob.dispose();
		}
		//*/
		
		public function xmlLoad(e:Event) {
			trace("xml cargado..");
			// PARSER DE XML-CONFIG
			var xml:XMLDocument = new XMLDocument(xmlLoader.data);
			var node:XMLNode = xml.firstChild;
			//node=node.firstChild;
			while (node!=null) {
				if (node.localName=="general") {
					if (node.attributes.long!=null)
						media.long=Number(node.attributes.long);
					if (node.attributes.reset!=null)
						media.resetTime=Number(node.attributes.reset);
					if (node.attributes.resetpage!=null)
						media.resetPage=Number(node.attributes.resetpage);
				}
				if (node.localName=="nadie") {
					if (node.attributes.url) {
						var l:Loader=new Loader();
						cover.removeChildren();
						cover.addChild(l);
						l.contentLoaderInfo.addEventListener(Event.COMPLETE, function(e){
							cover.width=stage.stageWidth;
							cover.height=stage.stageHeight;
						});
						l.load(new URLRequest(node.attributes.url));
					}
						
					if (node.attributes.time!=null) {
						coverTime=Number(node.attributes.time);
						coverTimer=new Timer(coverTime*1000);
						coverTimer.addEventListener(TimerEvent.TIMER, coverHide);
					}
				}
				if (node.localName=="source") {
					if (node.attributes.url!=null) {
						mediaList.push(node.attributes.url);
						trace(node.attributes.url);
					}
				}
				node=node.nextSibling;
			}
			
			media.setMediaList(mediaList);
		}
		
		
		public function analisis(e:Event=null) {
			// Analizar gestos Kinect
			if (device!=null && device.usersWithSkeleton.length>0) {
				gestureManager.update(device.usersWithSkeleton);
			}
			
			/*
			if (device!=null && device.usersWithSkeleton.length>0) {
				for (var i=0;i<device.usersWithSkeleton.length;i++) {
					_actionManager.compute(device.usersWithSkeleton[i]);
				}
			}
			//*/
			
			/*
			if (ob!=null && ob.isAlive()) {
				ob.processNextImage();
				// gestures
				if (ob.hasMoreGestures()) {
					ob.popNextGesture();
					var gestureName:String=ob.getGestureName();
					if (gestureName=="rightSwipeLeft") media.nextPage(); //|| gestureName=="leftSwipeLeft")
					if (gestureName=="leftSwipeRight") media.prevPage(); //gestureName=="rightSwipeRight"
					ob.releaseGesture();
				}
				
				//trace("> "+camera.visible);
				if (camera.visible) {
					trace("camera visible");
					// first time
					if (camera.numChildren==0) {
						var bm:Bitmap=new Bitmap(new BitmapData(ob.getImageWidth(),ob.getImageHeight(),false,0xFF0000));
						camera.addChild(bm);
						var sx:Number=stage.stageWidth/camera.width;
						var sy:Number=stage.stageHeight/camera.height;
						var ss:Number=1;
						if (sy<sx) ss=sy; else ss=sx;
						camera.scaleX=camera.scaleY=ss;
					}
					var b:Bitmap=(camera.getChildAt(0) as Bitmap);
					if (b!=null) {
						trace("bitmap");
						b.bitmapData=ob.copyRawImage(false,b.bitmapData);
					}
				}
			}
			//*/
			
		}
		
		
		
				// ---------------------------------------------------------------------------------- Kinect		
		
		public function iniciarKinect() {			
			// desconectar kinect al cerrar la app
			this.addEventListener(Event.CLOSING, appClosing, false, 0, true);
			
			// Kinect Init
			if (Kinect.isSupported()) {
				trace("Iniciando Kinect...");
				device=Kinect.getDevice();
				var settings:KinectSettings=new KinectSettings();
				settings.skeletonEnabled=true;
				//settings.rgbEnabled=true;
				//settings.rgbResolution=new Point(this.camW,this.camH);
				//settings.userMaskEnabled=true;
				//settings.userMaskResolution=new Point(640/(2*fer_escalar), 480/(2*fer_escalar)); // mitad que color
			
				//device.addEventListener(CameraImageEvent.RGB_IMAGE_UPDATE, camRgbUpdate);
				//device.addEventListener(UserEvent.USERS_MASK_IMAGE_UPDATE, camMaskUpdate);
				
				//settings.skeletonEnabled=true;
				
				device.addEventListener(UserEvent.USERS_ADDED, playerEnters);
				device.addEventListener(UserEvent.USERS_REMOVED, playerExits);
				device.start(settings);
				trace("Kinect iniciada");
				trace("Iniciando Gestos...");
				gestureManager=new FGestureManager();
				gestureManager.addEventListener(FSwipe.SWAP_EVENT_LEFT,_leftSwipeOccured);
				gestureManager.addEventListener(FSwipe.SWAP_EVENT_RIGHT,_rightSwipeOccured);
				
				/*
				_actionManager = new ActionManager(stage.frameRate);
				var rightHandLeftSwipe : LeftSwipe = new LeftSwipe(GesturePart.RIGHT_HAND);
				//var leftHandLeftSwipe : LeftSwipe = new LeftSwipe(GesturePart.LEFT_HAND);
				//var rightHandRightSwipe : RightSwipe = new RightSwipe(GesturePart.RIGHT_HAND);
				var leftHandRightSwipe : RightSwipe = new RightSwipe(GesturePart.LEFT_HAND);
				
				rightHandLeftSwipe.dispatcher.addEventListener(KinectGestureEvent.LEFT_SWIPE, _leftSwipeOccured);
				//leftHandLeftSwipe.dispatcher.addEventListener(KinectGestureEvent.LEFT_SWIPE, _leftSwipeOccured);
				//rightHandRightSwipe.dispatcher.addEventListener(KinectGestureEvent.RIGHT_SWIPE, _rightSwipeOccured);
				leftHandRightSwipe.dispatcher.addEventListener(KinectGestureEvent.RIGHT_SWIPE, _rightSwipeOccured);
				
				_actionManager.add(rightHandLeftSwipe);
				//_actionManager.add(leftHandLeftSwipe);
				//_actionManager.add(rightHandRightSwipe);
				_actionManager.add(leftHandRightSwipe);
				//*/
				trace("Gestos iniciados");
			} else {
				trace("no kinect");
			}
				
		}
		
		public function appClosing(e:Event) {
			if (device!=null) {
				trace("finalizando kinect");
				device.stop();
				//device.removeEventListener(UserEvent.USERS_MASK_IMAGE_UPDATE, camUpdate);
				//device.removeEventListener(CameraImageEvent.RGB_IMAGE_UPDATE, camRgbUpdate);
				//stage.removeEventListener(Event.ENTER_FRAME, camUpdate);
				device.removeEventListener(UserEvent.USERS_ADDED, playerEnters);
				device.removeEventListener(UserEvent.USERS_REMOVED, playerExits);
				device.dispose();
			}
		}
		
		public function playerEnters(event:UserEvent=null) {
			//this.comprobarEspectadores();
			/*
			for each (var u:User in event.users) {
				this.usuarios[u.userID]=u;
				trace("enter: "+u.userID);
			}
			//*/

			if (event!=null && event.users!=null) {
				for each (var u:User in event.users) {
					//this.usuarios[u.userID]=u;
					trace("enter: "+u.userID);
					gestureManager.add(u, SkeletonJoint.RIGHT_HAND, false); // dir left
					gestureManager.add(u, SkeletonJoint.LEFT_HAND, true); // dir right
				}
			}
			
			// esperar coverTime, y quitar cover (ocultar)
			if (coverTimer!=null) {
				coverTimer.reset();
				coverTimer.start();
			} else coverHide();
			
		}
		
		public function coverHide(e:Event=null) {
			TweenNano.to(cover, 1, {alpha:0});
		}
		
		
		public function playerExits(event:UserEvent=null) {
			/*
			for each (var u:User in event.users) {
				this.usuarios[u.userID]=null;
				//this.globos[u.userID]=null;
				trace("exits: "+u.userID);
			}
			//*/
			
			if (event!=null && event.users!=null) {
				for each (var u:User in event.users) {
					//this.usuarios[u.userID]=null;
					//this.globos[u.userID]=null;
					trace("exits: "+u.userID);
					gestureManager.remove(u);
				}
			}
			
			if (device==null || device.users.length==0) {
				if (coverTimer!=null) {
					coverTimer.reset();
					coverTimer.stop();
				}
				// mostrar cover
				TweenNano.to(cover, 1, {alpha: 1, onComplete:media.reset});
			}
		}

		public function _leftSwipeOccured(e:Event=null) {
			//trace("     <<<<< LEFT");
			media.nextPage();
		}
		
		public function _rightSwipeOccured(e:Event=null) {
			//trace("     RIGHT >>>>>");
			media.prevPage();
		}
		
		/*
		public function _leftSwipeOccured(event:KinectGestureEvent=null) {
			//trace("     <<<<< LEFT");
			media.nextPage();
		}
		
		public function _rightSwipeOccured(event:KinectGestureEvent=null) {
			//trace("     RIGHT >>>>>");
			media.prevPage();
		}
		//*/
		

	}
}
