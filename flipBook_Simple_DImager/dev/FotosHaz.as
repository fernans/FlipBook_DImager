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
	import com.fernans.ANE.obekPlugin.obekPlugin;
	import flash.display.Bitmap;
	
	public class FotosHaz extends MovieClip {
		
		private var resetTime:Number=-1;
		private var mediaList:Array=new Array();
		public var xmlLoader:URLLoader;
		
		// D-Imager
		var ob:obekPlugin=null;
		
		var camera:MovieClip;
		
		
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
			stage.addEventListener(Event.ENTER_FRAME, dimager); // analizar eventos D-Imager
			
			//cargar configuracion (config.xml)
			xmlLoader = new URLLoader();
			xmlLoader.addEventListener(Event.COMPLETE,xmlLoad);
			xmlLoader.load(new URLRequest("config.xml"));

			camera=new MovieClip();
			camera.visible=false;
			addChild(camera);

			//stage.addEventListener(MouseEvent.MOUSE_DOWN, function(e:MouseEvent){trace(e)});
			//stage.addEventListener(MouseEvent.MOUSE_UP, function(e:MouseEvent){trace(e)});
			//stage.addEventListener(MouseEvent.CLICK, function(e:MouseEvent){trace("click");});
		}
		
		public function keyb(e:KeyboardEvent) {
			//if (e.keyCode==32 && e.ctrlKey) ssCore.App.forceExitWindows({method:"reboot"}); 
			if ((e.keyCode==Keyboard.ESCAPE)) {// && e.ctrlKey);
				stage.nativeWindow.close();
			}
			//ssDebug.trace("Ctrl+ESPACIO");
			
			if (e.keyCode==Keyboard.RIGHT) media.nextPage();
			if (e.keyCode==Keyboard.LEFT) media.prevPage();
		
			if (e.keyCode==Keyboard.C) {
				trace("C");
				camera.visible=!camera.visible;
				trace(camera.visible);
			}
		}
		
		public function appClosing(e:Event) {
			//if (ob!=null) ob.dispose();
		}
		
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
		
		public function dimager(e:Event=null) {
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
		}

	}
}
