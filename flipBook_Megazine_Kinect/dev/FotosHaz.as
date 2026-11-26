package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.TimerEvent;
	import flash.events.KeyboardEvent;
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
	import org.flashsandy.display.DistortImage;
	import de.mightypirates.megazine.MegaZine;
	import flash.display.Bitmap;
	import flash.geom.Rectangle;
	import flash.display.Shape;
	import flash.desktop.NativeApplication;
	import flash.system.Capabilities;
	
	import com.as3nui.nativeExtensions.air.kinect.*;
	import com.as3nui.nativeExtensions.air.kinect.events.*;
	import com.as3nui.nativeExtensions.air.kinect.events.UserEvent;
	import com.as3nui.nativeExtensions.air.kinect.data.User;
	import com.as3nui.nativeExtensions.air.kinect.data.SkeletonBone;
	import com.as3nui.nativeExtensions.air.kinect.data.SkeletonJoint;
	
	
	public class FotosHaz extends MovieClip {
		
		// contenido
		public var mz:MegaZine=new MegaZine();
		// calibracion
		public var calibrandoVista:Boolean=false;
		public var calibrandoPunto:Point=null;
		// config guardada
		private var so:SharedObject;
		public var xmlLoader:URLLoader;
		public var TL:Point, TR:Point, BL:Point, BR:Point;
		// distorsion de vista
		private var mt:Matrix=new Matrix;
		public var distort:DistortImage=null;
		public var renderBm:BitmapData=null;
		public var renderShape:Shape=new Shape();
		// inactive timer
		private var resetTimer:Timer;
		private var resetTime:Number=-1;

		// kinect
		private var device:Kinect=null;
		private var gestureManager:FGestureManager=null;
		
		public function FotosHaz() {
			// constructor code
			stop();
			so=SharedObject.getLocal("config","/");
			addEventListener(Event.ADDED_TO_STAGE,init);
			
			mz.load("megazine.mz3");
			mz.visible=false;
			ref.addChild(mz);
			ref2.addChild(renderShape);
		}
		
		public function init(e:Event) {
			stage.addEventListener(KeyboardEvent.KEY_DOWN, this.keyb);
		
			if (!flash.system.Capabilities.isDebugger) {
				stage.displayState = StageDisplayState.FULL_SCREEN_INTERACTIVE;
				stage.scaleMode = StageScaleMode.EXACT_FIT;
				//stage.scaleMode=flash.display.StageScaleMode.SHOW_ALL;
				Mouse.hide();
			}
		
			//cargar configuracion (config.xml)
			xmlLoader = new URLLoader();
			xmlLoader.addEventListener(Event.COMPLETE,xmlLoad);
			xmlLoader.load(new URLRequest("config.xml"));
			
			// ajustar tamaño y posicion/rotation del stage
			if (so.data.x!=null) this.x=so.data.x;
			if (so.data.y!=null) this.y=so.data.y;
			if (so.data.scaleX!=null) this.scaleX=so.data.scaleX;
			if (so.data.scaleY!=null) this.scaleY=so.data.scaleY;
			if (so.data.rotation!=null) this.rotation=so.data.rotation;
			
			// ajustar 4-puntos visor salida
			TL=new Point(0,0); TR=new Point(stage.stageWidth,0);
			BL=new Point(0,stage.stageHeight); BR=new Point(stage.stageWidth,stage.stageHeight);
			if (so.data.TLx!=null) TL.x=so.data.TLx;
			if (so.data.TLy!=null) TL.y=so.data.TLy;
			if (so.data.TRx!=null) TR.x=so.data.TRx;
			if (so.data.TRy!=null) TR.y=so.data.TRy;
			if (so.data.BLx!=null) BL.x=so.data.BLx;
			if (so.data.BLy!=null) BL.y=so.data.BLy;
			if (so.data.BRx!=null) BR.x=so.data.BRx;
			if (so.data.BRy!=null) BR.y=so.data.BRy;
			
			// start drawing
			stage.addEventListener(Event.ENTER_FRAME, redraw);	// analizar eventos D-Imager/Kinect/GestureLib
			
			// preparar Kinect
			iniciarKinect();
		}
		
		
		public function redraw(e:Event=null) {
			// Analizar gestos Kinect
			if (device!=null && device.usersWithSkeleton.length>0) {
				gestureManager.update(device.usersWithSkeleton);
				//_actionManager.compute(device.usersWithSkeleton[0]);
				/*
				for (var i=0;i<device.usersWithSkeleton.length;i++) {
					_actionManager.compute(device.usersWithSkeleton[i]);
				}
				//*/
			}
			
			
			if (mz.width<1 || mz.height<1) return;

			if (renderBm==null)	renderBm=new BitmapData(mz.width,mz.height);
			if (distort==null) distort=new DistortImage(mz.width, mz.height,9,9); // 9x9 puntos de division
			
			if (renderBm!=null && distort!=null) {				
				renderBm.draw(mz);
				renderShape.graphics.clear();
				if (calibrandoVista) renderShape.graphics.lineStyle(1, 0x00FF00);
				distort.setTransform(renderShape.graphics,renderBm,TL,TR,BR,BL);
				if (calibrandoVista && calibrandoPunto!=null) {
					renderShape.graphics.lineStyle(3,0xFFFF00);
					renderShape.graphics.drawCircle(calibrandoPunto.x,calibrandoPunto.y,10);
				}
			}
			
		}
		
		public function keyb(e:KeyboardEvent) {
			// C 67
			if (e.keyCode==Keyboard.C) {
				if (calibrandoVista) fGuardarCalibracion();
				calibrandoVista=!calibrandoVista;
			}
			// escape 27
			if ((e.keyCode==Keyboard.ESCAPE)) {// && e.ctrlKey);
				if (calibrandoVista) fGuardarCalibracion();
				stage.nativeWindow.close();
			}
			
			var avance:Number=1;
			if (calibrandoVista) {
				if (e.ctrlKey) avance=10; else avance=1;
				if (calibrandoPunto!=null) {
					if (e.keyCode==Keyboard.RIGHT) calibrandoPunto.x+=avance;
					if (e.keyCode==Keyboard.LEFT) calibrandoPunto.x-=avance;
					if (e.keyCode==Keyboard.DOWN) calibrandoPunto.y+=avance;
					if (e.keyCode==Keyboard.UP) calibrandoPunto.y-=avance;
				} else {
					if (e.shiftKey) { // shift = scale
						if (e.keyCode==Keyboard.RIGHT) this.scaleX+=avance*0.01;
						if (e.keyCode==Keyboard.LEFT) this.scaleX-=avance*0.01;
						if (e.keyCode==Keyboard.DOWN) this.scaleY+=avance*0.01;
						if (e.keyCode==Keyboard.UP) this.scaleY-=avance*0.01;
					} else { // rotation & move
						if (e.altKey) { // rotation
							if (e.keyCode==Keyboard.RIGHT) this.rotation+=avance;
							if (e.keyCode==Keyboard.LEFT) this.rotation-=avance;
						} else { // move
							if (e.keyCode==Keyboard.RIGHT) this.x+=avance;
							if (e.keyCode==Keyboard.LEFT) this.x-=avance;
						} // always move
						if (e.keyCode==Keyboard.DOWN) this.y+=avance;
						if (e.keyCode==Keyboard.UP) this.y-=avance;
					}
				}
				if (e.keyCode==Keyboard.Q) calibrandoPunto=TL;
				if (e.keyCode==Keyboard.W) calibrandoPunto=TR;
				if (e.keyCode==Keyboard.A) calibrandoPunto=BL;
				if (e.keyCode==Keyboard.S) calibrandoPunto=BR;
				if (e.keyCode==Keyboard.Z) calibrandoPunto=null; // mover el stage
			} else {
				// no calibrando
				if (e.keyCode==Keyboard.RIGHT) {
					avanzarPagina();
				}
				if (e.keyCode==Keyboard.LEFT) {
					retrocederPagina();
				}
			}
			// reset calibracion
			if ((e.keyCode==Keyboard.R) && e.ctrlKey) fReset(null);
		}
		
		public function xmlLoad(e:Event) {
			trace("xml cargado..");
			// PARSER DE XML-CONFIG
			var xml:XMLDocument = new XMLDocument(xmlLoader.data);
			var node:XMLNode = xml.firstChild;
			//node=node.firstChild;
			while (node!=null) {
				if (node.localName=="general") {
					if (node.attributes.reset!=null)
						resetTime=Number(node.attributes.reset);
				}
				node=node.nextSibling;
			}
			
			// iniciar resetTimer
			resetTimer=new Timer(resetTime*1000,0);  // fResetTime expresado en segundos
			resetTimer.addEventListener(TimerEvent.TIMER,fResetTime);
			resetTimer.start();
		}
		public function fResetTime(e:Event) {
			trace("resetTime");
			mz.gotoPage(3,true);
		}
		public function activity() {
			resetTimer.stop();
			resetTimer.reset();
			resetTimer.start();
		}
		
		public function fReset(e:Event) {
			trace("antes de reset");
			calibrandoVista=false;
			so.clear();
			so.flush();
			trace("tras reset");
			stage.nativeWindow.close();
		}

		public function fGuardarCalibracion(e:Event=null) {
			// guardar posicion y tamaño del stage
			so.data.x=this.x;
			so.data.y=this.y;
			so.data.scaleX=this.scaleX;
			so.data.scaleY=this.scaleY;
			so.data.rotation=this.rotation;
			// guardar 4-puntos visor
			so.data.TLx=TL.x;
			so.data.TLy=TL.y;
			so.data.TRx=TR.x;
			so.data.TRy=TR.y;
			so.data.BLx=BL.x;
			so.data.BLy=BL.y;
			so.data.BRx=BR.x;
			so.data.BRy=BR.y;
			so.flush();
		}
		
		public function avanzarPagina() {
			trace("next");
			if (mz.currentPage>(mz.pageCount-3)) mz.gotoPage(3,true);
			mz.gotoNextPage();
			activity();
		}
		public function retrocederPagina() {
			trace("prev");
			if (mz.currentPage<3) mz.gotoPage(mz.pageCount-4,true);
			mz.gotoPreviousPage();
			activity();			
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
				_actionManager = new ActionManager(stage.frameRate*0.5);
				//var rightHandLeftSwipe : HorizontalSwipe = new HorizontalSwipe(GesturePart.RIGHT_HAND,null,true);
				//var leftHandRightSwipe : HorizontalSwipe = new HorizontalSwipe(GesturePart.LEFT_HAND,null,true);
				
				var rightHandLeftSwipe : LeftSwipe = new LeftSwipe(GesturePart.RIGHT_HAND);
				////var leftHandLeftSwipe : LeftSwipe = new LeftSwipe(GesturePart.LEFT_HAND);
				////var rightHandRightSwipe : RightSwipe = new RightSwipe(GesturePart.RIGHT_HAND);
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
			//*
			for each (var u:User in event.users) {
				//this.usuarios[u.userID]=u;
				trace("enter: "+u.userID);
				gestureManager.add(u, SkeletonJoint.RIGHT_HAND, false); // dir left
				gestureManager.add(u, SkeletonJoint.LEFT_HAND, true); // dir right
			}
			//*/
		}
		
		
		public function playerExits(event:UserEvent=null) {
			//*
			for each (var u:User in event.users) {
				//this.usuarios[u.userID]=null;
				//this.globos[u.userID]=null;
				trace("exits: "+u.userID);
				gestureManager.remove(u);
			}
			//*/
		}

		public function _leftSwipeOccured(e:Event) {
			trace("     <<<<< LEFT");  
			avanzarPagina();
		}
		public function _rightSwipeOccured(e:Event) {
			trace("     RIGHT >>>>>");
			retrocederPagina();
		}
		
		/*
		public function _leftSwipeOccured(event:KinectGestureEvent=null) {
			//trace("     <<<<< LEFT");
			avanzarPagina();
		}
		
		public function _rightSwipeOccured(event:KinectGestureEvent=null) {
			//trace("     RIGHT >>>>>");
			retrocederPagina();
		}
		//*/
		

	}
}