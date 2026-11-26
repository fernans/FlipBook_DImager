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
	import com.fernans.ANE.obekPlugin.obekPlugin;
	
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
		// D-Imager
		var ob:obekPlugin=null;
		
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
			
			// start drawing
			stage.addEventListener(Event.ENTER_FRAME, redraw);
		}
		
		public function appClosing(e:Event) {
			if (ob!=null) ob.dispose();
		}
		
		public function redraw(e:Event=null) {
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
			
			// analizar D-Imager
			dimager();
		}
		
		public function dimager() {
			if (ob!=null && ob.isAlive()) {
				ob.processNextImage();
				//ob.log("FRAME "+ob.getFramenum().toString());
				//candidates.text=ob.getNumOfCandidates().toString();
				//players.text=ob.getNumOfPlayers().toString();
				
				/*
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
				//*/
				
				// gestures
				if (ob.hasMoreGestures()) {
					//gestures.text=">";
					ob.popNextGesture();
					//gestures.text=ob.getGesturePlayerId().toString();
					var gestureName:String=ob.getGestureName();
					//framesShowingGesture=25;
					if (gestureName=="rightSwipeLeftt" || gestureName=="leftSwipeLeft") this.avanzarPagina();
					if (gestureName=="rightSwipeRight" || gestureName=="leftSwipeRight") this.retrocederPagina();
					ob.releaseGesture();
				} //else gestures.text="-";  // keep visible last gesture
				/*
				if (framesShowingGesture>0) {
					framesShowingGesture--; // count down frames
					if (framesShowingGesture==0) { // hide last gesture
						gestures.text="-";
						gesturesName.text="-"
					}
				}
				//*/
				/*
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
				//*/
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

	}
}