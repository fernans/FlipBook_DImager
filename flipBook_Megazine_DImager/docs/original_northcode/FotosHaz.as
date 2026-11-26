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
	import fl.data.DataProvider;
	import fl.controls.ComboBox;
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
	
	public class FotosHaz extends MovieClip {
		
		private static const NUMSENSORES=50;
		
		public var frameNum:Number=0;
		
		public var calibrando:Boolean=false;
		public var calibrandoVista:Boolean=false;
		private var listaCamaras:DataProvider=new DataProvider();
		private var t:Timer;
		
		//private var ref:MovieClip=new MovieClip();
		//private var ref2:MovieClip=new MovieClip();
		//private var ref3:MovieClip=new MovieClip();
		private var cam:Camera;
		private var vid:Video;
		private var bm:BitmapData;
		private var mt:Matrix=new Matrix;
		
		public var pointLeft:Point, pointRight:Point;
		public var sensores:Array=new Array();
		
		public var timerDetector:Timer;
		public var numBlobs:Number=0;
		public var centroX:Number=0;
		public var centroY:Number=0;
		
		
		private var so:SharedObject;
		private var cW:Number;
		private var cH:Number;
		private var cFps:Number;
		public var cFlipH:Boolean;
		
		private var resetTime:Number=-1;
		private var long:Number=0.5; //	% paso pagina
		private var mediaList:Array=new Array();
		public var xmlLoader:URLLoader;
		
		public var mz:MegaZine=new MegaZine();
		public var media:Media=new Media();
		
		public var distort:DistortImage=null;
		public var renderBm:BitmapData=null;
		public var renderShape:Shape=new Shape();
		public var TL:Point, TR:Point, BL:Point, BR:Point;
		public var calibrandoPunto:Point=null;
		
		public function FotosHaz() {
			ssCore.init();
			ssDefaults.synchronousCommands=false;
			// constructor code
			stop();
			so=SharedObject.getLocal("config","/");
			
			addEventListener(Event.ADDED_TO_STAGE,init);
			
			mz.load("megazine.mz3");
			//this.addChild(ref);
			//this.addChild(ref2);
			//this.addChild(ref3);
			ref2.addChild(mz);
			ref2.addChild(renderShape);
			ref.addChild(media);
		}
		
		public function init(e:Event) {
			
			//addEventListener(KeyboardEvent.KEY_DOWN, this.keyb);
			stage.addEventListener(KeyboardEvent.KEY_DOWN, this.keyb);
			ssDebug.trace("init");
			//media.addEventListener(KeyboardEvent.KEY_DOWN, this.keyb);
		
			//stage.displayState = StageDisplayState.FULL_SCREEN_INTERACTIVE;
			//stage.scaleMode = StageScaleMode.EXACT_FIT;
			stage.scaleMode=flash.display.StageScaleMode.SHOW_ALL;
			//fscommand("fullscreen","true");
			Mouse.hide();
		
			bCalibrar.addEventListener(MouseEvent.CLICK,fCalibrar);
		
			//cargar configuracion (config.xml)
			xmlLoader = new URLLoader();
			xmlLoader.addEventListener(Event.COMPLETE,xmlLoad);
			xmlLoader.load(new URLRequest("config.xml"));
			
			listaCamaras.addItems(Camera.names);
			cam=null;
			if (so.data.camera!=null) {
				cam=Camera.getCamera(so.data.camera);
			} else {//buscar "imaging"
				for (var c:int=0;c<Camera.names.length;c++) {
					if ((Camera.names[c] as String).indexOf("imaging")>-1) {
						//encontrada
						cam=Camera.getCamera(c.toString());
						so.data.camera=c.toString();
						so.flush();
						break;
					}
				}
			}
			if (cam==null) cam=Camera.getCamera();
			
			cW=640;
			cH=480;
			cFps=30;
			cFlipH=false;
			
			if (so.data.cWidth!=null) cW=so.data.cWidth;
			if (so.data.cHeight!=null) cH=so.data.cHeight;
			if (so.data.cFps!=null) cFps=so.data.cFps;
			if (so.data.cFlipH!=null) cFlipH=so.data.cFlipH;
			
			vid=new Video(stage.stageWidth,stage.stageHeight);
			setCameraMode();
			vid.attachCamera(cam);
			
			cW=cam.width;
			cH=cam.height;
			cFps=cam.fps;
			so.data.cWidth=cW;
			so.data.cHeight=cH;
			so.data.cFps=cFps;
			so.data.cFlipH=cFlipH;
			so.flush();
			
			var pLX:Number=100; var pLY:Number=240;
			var pRX:Number=540; var pRY:Number=240;
			
			if (so.data.pLX!=null) pLX=so.data.pLX;
			if (so.data.pLY!=null) pLY=so.data.pLY;
			if (so.data.pRX!=null) pRX=so.data.pRX;
			if (so.data.pRY!=null) pRY=so.data.pRY;
			
			pointLeft=new Point(pLX,pLY);
			pointRight=new Point(pRX,pRY);
			
			// crear sensores
			for (var i:int=0; i<NUMSENSORES;i++) {
				var s:Sensor=new Sensor();
				// agregar referencia a video (para auto sensor)
				s.setVideo(vid,mt);
				sensores.push(s);
			}
			recolocarSensores();
			
			timerDetector=new Timer(40); //33ms=30fps 40ms = 25fps   50ms=20fps
			timerDetector.addEventListener(TimerEvent.TIMER, detectarMovimiento);
			timerDetector.start();
			//addEventListener(Event.ENTER_FRAME, detectarMovimiento);
			
			// leer infor de sensores
			if (so.data.sensores!=null) {
				// sacar info de "umbral" de los sensores
				var umbrales:Array=so.data.sensores;
				for (var j:int=0;j<NUMSENSORES;j++) {
					var ss:Sensor=sensores[j] as Sensor;
					if (j<=umbrales.length)	ss.umbral=umbrales[j];
				}
			}
			
			// ajustar tamaño y posicion del stage
			if (so.data.x!=null) this.x=so.data.x;
			if (so.data.y!=null) this.y=so.data.y;
			if (so.data.scaleX!=null) this.scaleX=so.data.scaleX;
			if (so.data.scaleY!=null) this.scaleY=so.data.scaleY;
			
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
			
			//calibrar(true);
			calibrar(false);

			//stage.addEventListener(MouseEvent.MOUSE_DOWN, function(e:MouseEvent){trace(e)});
			//stage.addEventListener(MouseEvent.MOUSE_UP, function(e:MouseEvent){trace(e)});
			//stage.addEventListener(MouseEvent.CLICK, function(e:MouseEvent){trace("click");});
			t=new Timer(2000,1);
			t.addEventListener(TimerEvent.TIMER,fReferencia);
			t.start();
			
			stage.addEventListener(Event.ENTER_FRAME, redraw);
		}
		
		public function redraw(e:Event=null) {
			if (mz.width<1 || mz.height<1) return;

			if (renderBm==null)	renderBm=new BitmapData(mz.width,mz.height);
			if (distort==null) distort=new DistortImage(mz.width, mz.height,9,9); // 9,9
			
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
			if (e.keyCode==Keyboard.C || e.keyCode==ssKey.VK_C) {
				if (calibrando)	{
					calibrar(false);
					calibrandoVista=true;
				} else if (calibrandoVista) {
					calibrar(false);
					calibrandoVista=false;
				} else calibrar(true);
			}
			// espacio 32
			if ((e.keyCode==Keyboard.SPACE || e.keyCode==ssKey.VK_SPACE) && e.ctrlKey) // ssCore.App.forceExitWindows({method:"shutdown"}); reboot logoff shutdown
			//ssDebug.trace("Ctrl+ESPACIO");
			
			var avance:Number=1;
			if (calibrando) {
				if (e.ctrlKey) avance=10; else avance=1;
				if (e.shiftKey) { // escalar
					avance*=0.001;
					if (e.keyCode==Keyboard.RIGHT || e.keyCode==ssKey.VK_RIGHT) this.scaleX*=1+avance;
					if (e.keyCode==Keyboard.LEFT || e.keyCode==ssKey.VK_LEFT) this.scaleX*=1-avance;
					if (e.keyCode==Keyboard.DOWN || e.keyCode==ssKey.VK_DOWN) this.scaleY*=1+avance;
					if (e.keyCode==Keyboard.UP || e.keyCode==ssKey.VK_UP) this.scaleY*=1-avance;
				} else { // mover
					if (e.keyCode==Keyboard.RIGHT || e.keyCode==ssKey.VK_RIGHT) this.x+=avance;
					if (e.keyCode==Keyboard.LEFT || e.keyCode==ssKey.VK_LEFT) this.x-=avance;
					if (e.keyCode==Keyboard.DOWN || e.keyCode==ssKey.VK_DOWN) this.y+=avance;
					if (e.keyCode==Keyboard.UP || e.keyCode==ssKey.VK_UP) this.y-=avance;
				}
			} else if (calibrandoVista) {
				if (e.ctrlKey) avance=10; else avance=1;
				if (calibrandoPunto!=null) {
					if (e.keyCode==Keyboard.RIGHT || e.keyCode==ssKey.VK_RIGHT) calibrandoPunto.x+=avance;
					if (e.keyCode==Keyboard.LEFT || e.keyCode==ssKey.VK_LEFT) calibrandoPunto.x-=avance;
					if (e.keyCode==Keyboard.DOWN || e.keyCode==ssKey.VK_DOWN) calibrandoPunto.y+=avance;
					if (e.keyCode==Keyboard.UP || e.keyCode==ssKey.VK_UP) calibrandoPunto.y-=avance;
				}
				if (e.keyCode==Keyboard.Q || e.keyCode==ssKey.VK_Q) calibrandoPunto=TL;
				if (e.keyCode==Keyboard.W || e.keyCode==ssKey.VK_W) calibrandoPunto=TR;
				if (e.keyCode==Keyboard.A || e.keyCode==ssKey.VK_A) calibrandoPunto=BL;
				if (e.keyCode==Keyboard.S || e.keyCode==ssKey.VK_S) calibrandoPunto=BR;
			} else if (!calibrando) {
				// no calibrando
				if (e.keyCode==Keyboard.RIGHT || e.keyCode==ssKey.VK_RIGHT) {
					trace("next");
					if (mz.currentPage>(mz.pageCount-3)) mz.gotoPage(3,true);
					mz.gotoNextPage();
				}
				if (e.keyCode==Keyboard.LEFT) {
					trace("prev");
					if (mz.currentPage<3) mz.gotoPage(mz.pageCount-4,true);
					mz.gotoPreviousPage();
				}
			}
			// reset calibracion
			if ((e.keyCode==Keyboard.R || e.keyCode==ssKey.VK_R) && e.ctrlKey) fReset(null);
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
				/*
				if (node.localName=="source") {
					if (node.attributes.url!=null) {
						mediaList.push(node.attributes.url);
						trace(node.attributes.url);
					}
				}
				//*/
				node=node.nextSibling;
			}
			
			//media.setMediaList(mediaList);
		}
		
		public function calibrar(e:Boolean) {
			var i:int;
			if (e) {
				calibrando=true;
				Mouse.show();
				cruceta.alpha=1;
				mz.visible=false;
				renderShape.visible=false;
				//media.visible=false;
				media.gotoAndStop(2);
				vid.visible=true;
				if (cFlipH) vid.x=stage.stageWidth; else vid.x=0;
				gotoAndStop("calibrar");
				//entrar en calibracion

				ref.addChild(vid);
				left.x=pointLeft.x; left.y=pointLeft.y;
				right.x=pointRight.x; right.y=pointRight.y;
				//left.addEventListener(MouseEvent.MOUSE_UP, fUpdateCursorPos);
				//right.addEventListener(MouseEvent.MOUSE_UP, fUpdateCursorPos);
				//left.addEventListener(MouseEvent.MOUSE_MOVE, fUpdateCursorPos);
				//right.addEventListener(MouseEvent.MOUSE_MOVE, fUpdateCursorPos);
				bVolver.addEventListener(MouseEvent.CLICK,fVolver);
				bReferencia.addEventListener(MouseEvent.CLICK,fReferencia);
				bReset.addEventListener(MouseEvent.CLICK,fReset);
			
				ref.enabled=true;
				//agregar sensores (visibles)
				for (i=0; i<sensores.length; i++) {
					ref.addChild(sensores[i] as Sensor);
					//(sensores[i] as Sensor).setEvents();
				}
				//addEventListener(MouseEvent.MOUSE_OVER, function(e:Event){trace("over");} );
				
				if (camaras!=null) {
					camaras.dataProvider=listaCamaras;
					camaras.invalidate();
					camaras.addEventListener(Event.CHANGE, fSelectCamera);	
				}
				if (cam!=null) {
					if (tWidth!=null) tWidth.text=cam.width.toString();
					if (tHeight!=null) tHeight.text=cam.height.toString();
					if (tFps!=null) tFps.text=cam.fps.toString();
					if (bSet!=null) bSet.addEventListener(MouseEvent.CLICK, fSetCameraParams);
					tFlipH.selected=cFlipH;
				}
			
			} else {
				calibrando=false;
				calibrandoPunto=null;
				Mouse.hide();
				cruceta.alpha=0;
				mz.visible=false;
				renderShape.visible=true;
				//media.visible=true;
				media.gotoAndStop(1);
				vid.visible=false;
				gotoAndStop("fotos");
				bCalibrar.addEventListener(MouseEvent.CLICK,fCalibrar);
				stage.addEventListener(KeyboardEvent.KEY_DOWN, this.keyb);
				//saliendo de calibracion
				if (ref.contains(vid)) ref.removeChild(vid);
				//quitar sensores (invisibles)
				for (i=0; i<sensores.length; i++) {
					if (ref.contains(sensores[i] as Sensor)) {
						ref.removeChild(sensores[i] as Sensor);
						//(sensores[i] as Sensor).removeEvents();
					}
				}
				fSalirCalibrar(null);
			}
		}
		
		public function fVolver(e:Event) {
			calibrar(false);
		}
		
		public function fCalibrar(e:Event) {
			calibrar(true);
		}
		
		public function fReset(e:Event) {
			trace("antes de reset");
			calibrar(false);
			calibrandoVista=false;
			so.clear();
			so.flush();
			trace("tras reset");
			ssCore.App.forceQuit();
		}
		
		public function fSetCameraParams(e:Event) {
			if (Number(tWidth.text)>0) cW=Number(tWidth.text);
			if (Number(tHeight.text)>0) cH=Number(tHeight.text);
			if (Number(tFps.text)>0) cFps=Number(tFps.text);
			cFlipH=tFlipH.selected;
			
			setCameraMode();
		}
		
		public function fSelectCamera(e:Event) {
			var nombre:String=(camaras.selectedIndex).toString();
			vid.attachCamera(null); //soltar la camara
			cam=null;
			cam=Camera.getCamera(nombre);
			if (cam!=null) {
				setCameraMode();
				so.data.camera=nombre;
				t.start();
			}
		}
		
		public function setCameraMode() {
			cam.setMode(cW,cH,cFps,false);
			cW=cam.width;
			cH=cam.height;
			cFps=cam.fps;
			so.data.cWidth=cW;
			so.data.cHeight=cH;
			so.data.cFps=cFps;
			so.data.cFlipH=cFlipH;
			so.flush();

			if (vid!=null) {
				vid.attachCamera(cam);
				bm=new BitmapData(vid.width,vid.height,false,0x000000);
			}

			if (cFlipH) {
				vid.scaleX=-1;
				vid.x=stage.stageWidth;
			} else {
				vid.scaleX=1;
				vid.x=0;
			}
			if (calibrando) {
				tWidth.text=cam.width.toString();
				tHeight.text=cam.height.toString();
				tFps.text=cam.fps.toString();
			}
			mt.identity();
			if (cFlipH) {
				mt.scale(-1,1);
				mt.translate(vid.width,0);
			}
			for (var i:int=0;i<sensores.length;i++) (sensores[i] as Sensor).setVideo(vid,mt);
		}
		
		public function fUpdateCursorPos(e:MouseEvent) {
			//if (e.buttonDown) {
				if (e.target==left) {
					trace("left");
					pointLeft.x=left.x; pointLeft.y=left.y;
					so.data.pLX=left.x;
					so.data.pLY=left.y;
					so.flush();
					recolocarSensores();
				} else if (e.target==right) {
					trace("right");
					pointRight.x=right.x; pointRight.y=right.y;
					so.data.pRX=right.x;
					so.data.pRY=right.y;
					so.flush();
					recolocarSensores();
				}
			//}
		}
		
		public function recolocarSensores() {
			var cuantos:Number = sensores.length;
			var s:Sensor;
			if (cuantos>1) {
				var slopeX:Number=(pointRight.x-pointLeft.x)/(cuantos-1);
				var slopeY:Number=(pointRight.y-pointLeft.y)/(cuantos-1);
				var acumX:Number=pointLeft.x;
				var acumY:Number=pointLeft.y;
				for (var i:int=0;i<cuantos;i++) {
					s=(sensores[i] as Sensor);
					s.x=acumX; s.y=acumY;
					s.setColorRef();
					acumX+=slopeX; acumY+=slopeY;
				}
			} else if (cuantos==1) {
				s=(sensores[0] as Sensor);
				s.x=(pointRight.x+pointLeft.x)/2;
				s.y=(pointRight.y+pointLeft.y)/2;
				s.setColorRef();
			}
		}
		
		public function fSalirCalibrar(e:Event) {
			// guardar info de sensores
			// sacar info de "umbral" de los sensores
			var umbrales:Array=new Array();
			for (var j:int=0;j<NUMSENSORES;j++) {
				var ss:Sensor=sensores[j] as Sensor;
				umbrales.push(ss.umbral);
			}
			so.data.sensores=umbrales;
			// guardar posicion y tamaño del stage
			so.data.x=this.x;
			so.data.y=this.y;
			so.data.scaleX=this.scaleX;
			so.data.scaleY=this.scaleY;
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
		
		public function fReferencia(e:Event) {
			// saltar a pagina 4 (1=tapa, 2y3 repiten las ultimas)
			for (var i:int=0;i<sensores.length;i++) (sensores[i] as Sensor).setColorRef();
		}
		
		public function detectarMovimiento(e:Event) {
			var s:Sensor;
			numBlobs=0;
			centroX=0;
			centroY=0;
			
			/* los sensores informaran
			for (var i:int=0;i<sensores.length;i++) {
				s=(sensores[i] as Sensor);
				if (s.isActive()) {
					numBlobs++;
					centroX+=s.x;
					centroY+=s.y;
				}
			}
			//*/
			
			// yo compruebo los pixels aqui
			if (vid!=null) {
				bm.draw(vid,mt);
				var active:Boolean;
				for (var i:int=0;i<sensores.length;i++) {
					s=(sensores[i] as Sensor);
					
					//if (flipH) x=vid.width-x;
					var col:uint=bm.getPixel(s.x,s.y);
					var colR=(col & 0xFF0000)>>16;
					var colG=(col & 0x00FF00)>>8;
					var colB=(col & 0x0000FF);
					active=(Math.abs(colR-s.refR)>s.umbral || Math.abs(colG-s.refG)>s.umbral || Math.abs(colB-s.refB)>s.umbral);
					s.setActive(active);
					if (active) {
						numBlobs++;
						centroX+=s.x;
						centroY+=s.y;
					}
				}
			}

			
			if (numBlobs>0) {
				centroX/=numBlobs;
				centroY/=numBlobs;
			}
			
			if (numBlobs>0) {
				cruceta.targetX=centroX;
				cruceta.targetY=centroY;
				cruceta.setVisible(true);
			} else {
				//mantiene el ultimo target
				cruceta.setVisible(false);
			}
			
			if (calibrando) {
				if (contador!=null)	contador.text=numBlobs.toString();
				if (textX!=null) textX.text=centroX.toString();
				if (textY!=null) textY.text=centroY.toString();
			}

		}

	}
	
}
