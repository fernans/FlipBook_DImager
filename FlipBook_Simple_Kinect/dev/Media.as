package  {
	
	import flash.display.MovieClip;
	import flash.display.DisplayObject;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import fl.transitions.Tween;
	import fl.motion.easing.Elastic;
	import fl.motion.easing.Linear;
	import flash.net.URLRequest;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.events.KeyboardEvent;
	import flash.media.SoundTransform;
	import flash.media.Sound;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	
	public class Media extends MovieClip {
		
		private var relX:Number;
		private var relY:Number;
		private var origX:Number;
		private var origY:Number;
		public var long:Number=0.5;
		public var resetTime:Number=-1;
		private var resetTimer:Timer=null;
		public var resetPage:Number=1;
		private var pulsado:Boolean=false;
		private var current:Number=0;
		private var mediaList:Array=null;
		private var transicion:Tween;
		
		public function Media() {
			// constructor code
			stop();
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event) {
			addEventListener(MouseEvent.MOUSE_DOWN, pulsar);
			//addEventListener(MouseEvent.MOUSE_MOVE, mover);
			addEventListener(MouseEvent.MOUSE_MOVE, soltar);
			//addEventListener(MouseEvent.MOUSE_UP, soltar);
		}
		
		
		public function setMediaList(ml:Array) {
			mediaList=ml;
			current=0;
			
			//posicionar contenidos (en media)
			var ancho:Number=stage.stageWidth;
			p1.x=-ancho*2;
			p2.x=-ancho;
			p3.x=0;
			p4.x=ancho;
			p5.x=ancho*2;
			
			//iniciar carga de los 5 iniciales (3 primeros, + 2 ultimos)
			if (mediaList.length>0) {
				var l:Loader;
				//ant.ant.
				while (p1.numChildren>0) p1.removeChildAt(0);
				p1.addChild(loadContent(mediaList[mediaList.length-2] as String));
				//l=new Loader();
				//p1.addChild(l);
				////l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				//l.load(new URLRequest(mediaList[mediaList.length-2] as String));
				trace(mediaList[mediaList.length-2] as String);
				
				//ant.
				while (p2.numChildren>0) p2.removeChildAt(0);
				p2.addChild(loadContent(mediaList[mediaList.length-1] as String));
				//l=new Loader();
				//p2.addChild(l);
				////l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				//l.load(new URLRequest(mediaList[mediaList.length-1] as String));
				//trace(mediaList[mediaList.length-1] as String);
				
				//central
				while (p3.numChildren>0) p3.removeChildAt(0);
				p3.addChild(loadContent(mediaList[0] as String));
				//l=new Loader();
				//p3.addChild(l);
				////l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				//l.load(new URLRequest(mediaList[0] as String));
				//trace(mediaList[0] as String);
				
				//sig.
				while (p4.numChildren>0) p4.removeChildAt(0);
				p4.addChild(loadContent(mediaList[1] as String));
				//l=new Loader();
				//p4.addChild(l);
				////l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				//l.load(new URLRequest(mediaList[1] as String));
				//trace(mediaList[1] as String);
				
				//sig.sig.
				while (p5.numChildren>0) p5.removeChildAt(0);
				p5.addChild(loadContent(mediaList[2] as String));
				//l=new Loader();
				//p5.addChild(l);
				////l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				//l.load(new URLRequest(mediaList[2] as String));
				//trace(mediaList[2] as String);
			}
		}
		
		public function loadContent(url:String):DisplayObject {
			// get Extension
			var extension:String = url.substring(url.lastIndexOf(".")+1, url.length);
			if (extension.toLocaleLowerCase()=="mov") {
				var v:Fvideo=new Fvideo();
				v.filename=url;
				//l.addChild(v);
				return v;
			} else {
				var l=new Loader();
				//l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				l.load(new URLRequest(url));
			}
			return l;
		}
				
		public function loaded(e:Event) {
			trace(">>>");
			var l:LoaderInfo=e.target as LoaderInfo;
			trace(l.contentType);
			if (l.contentType=="application/x-shockwave-flash") {
				trace("SIP");
				var p:Fvideo = l.content as Fvideo;
				trace(p.ns);
				p.ns.soundTransform=new SoundTransform(1);
			} else trace("NOP");
		}
		
		public function pulsar(e:MouseEvent) {
			if (x==0) {
				relX=e.stageX-x;
				relY=e.stageY-y;
				origX=e.stageX;
				origY=e.stageY;
				pulsado=true;
				if (resetTimer!=null) resetTimer.stop();
			}
		}
		
		public function soltar(e:MouseEvent) {
			//pulsado=false;
			resetTimeoutTimer();
			// calcular distancia recorrida
			// para paso de pagina automatico
			var distancia=Math.abs(origX-e.stageX);
			if (pulsado && distancia>(stage.stageWidth*long)) {
				pulsado=false;
				//salto pagina
				//var vel:Number=2*((stage.stageWidth-distancia)/stage.stageWidth);
				//vel=1;
				if (e.stageX<origX) {
					this.nextPage();
				} else {
					this.prevPage();
				}
			} else {
				// deshacer traslacion
				//transicion=new Tween(this,"x",Linear.easeOut,this.x,0,1,true);
			}
			
		}
		
		public function resetTimeoutTimer() {
			if (resetTimer==null) {
				resetTimer=new Timer(resetTime*1000,1);
				resetTimer.addEventListener(TimerEvent.TIMER, reset);
			}
			resetTimer.start();
		}
		public function silenciarCentral() {
			//silenciar central
			if ((p3.getChildAt(0) is Fvideo)) {
				var temp:Fvideo=(p3.getChildAt(0) as Fvideo);
				if (temp!=null) {
					temp.ns.soundTransform=new SoundTransform(0);
					temp.ns.pause();
				}
			}
		}
		public function sonarCentral() {
			// aplicar volumen al nuevo central
			if (p3.getChildAt(0) is Fvideo) {
				var temp:Fvideo=(p3.getChildAt(0) as Fvideo);
				if (temp!=null) {
					temp.ns.soundTransform=new SoundTransform(1);
					temp.videoPlay();
					//temp.ns.seek(0);
					//temp.ns.play();
				}
			}
		}
		
		public function nextPage() {
			pulsado=false;
			resetTimeoutTimer();
			silenciarCentral();
			// desplazar a izquierdas (next)
			trace("next");
			var m:MovieClip=p1.getChildAt(0) as MovieClip;
			if (m!=null) while (m.numChildren>0) m.removeChildAt(0);
			p1.removeChildAt(0);
			m=null; // perder referencia, para ayudar al GarbageCollector
			p1.addChild(p2.getChildAt(0));
			p2.addChild(p3.getChildAt(0));
			p3.addChild(p4.getChildAt(0));
			p4.addChild(p5.getChildAt(0));
			
			current++;
			if (current>=mediaList.length) current-=mediaList.length;
			var cargar=current+2;
			while (cargar>=mediaList.length) cargar-=mediaList.length;
			p5.addChild(loadContent(mediaList[cargar] as String));
			//var l:Loader=new Loader();
			//p5.addChild(l);
			//l.load(new URLRequest(mediaList[cargar] as String));
			
			var vel:Number=1;
			transicion=new Tween(this,"x",Linear.easeInOut,this.x+stage.stageWidth,0,vel,true);
			
			sonarCentral();
		}
		
		public function prevPage() {
			pulsado=false;
			resetTimeoutTimer();
			silenciarCentral();
			// desplazar a derechas (prev)
			trace("prev");
			var m:MovieClip=p5.getChildAt(0) as MovieClip;
			if (m!=null) while (m.numChildren>0) m.removeChildAt(0);
			p5.removeChildAt(0);
			m=null; // perder referencia, para ayudar al GarbageCollector
			p5.addChild(p4.getChildAt(0));
			p4.addChild(p3.getChildAt(0));
			p3.addChild(p2.getChildAt(0));
			p2.addChild(p1.getChildAt(0));
			
			current--;
			if (current<0) current+=mediaList.length;
			var cargar=current-2;
			while (cargar<0) cargar+=mediaList.length;
			p1.addChild(loadContent(mediaList[cargar] as String));
			//var l:Loader=new Loader();
			//p1.addChild(l);
			//l.load(new URLRequest(mediaList[cargar] as String));
			
			var vel:Number=1;
			transicion=new Tween(this,"x",Linear.easeInOut,this.x-stage.stageWidth,0,vel,true);
			
			sonarCentral();
		}
		
		
		
		public function mover(e:MouseEvent) {
			if (pulsado) {
				x=e.stageX-relX;
				//y=e.stageY-relY;
				//if (!e.buttonDown) {
					// final de arrastre
					// lanzar YA el paso de pagina, si corresponde
				//	soltar(null);
				//}
			}
		}
		
		public function reset(e:Event=null) {			
			current=(resetPage-1);
			var cargar:int;
			var l:Loader;
			var m:MovieClip;
			// -2			
			cargar=current-2;
			while (cargar<0) cargar+=mediaList.length;
			p1.removeChildren();
			p1.addChild(loadContent(mediaList[cargar] as String));
			//l=new Loader();
			//p1.removeChildAt(0);
			//p1.addChild(l);
			//l.load(new URLRequest(mediaList[cargar] as String));
			
			// -1			
			cargar=current-1;
			while (cargar<0) cargar+=mediaList.length;
			p2.removeChildren();
			p2.addChild(loadContent(mediaList[cargar] as String));
			//l=new Loader();
			//p2.removeChildAt(0);
			//p2.addChild(l);
			//l.load(new URLRequest(mediaList[cargar] as String));
			
			// central			
			cargar=current;
			while (cargar<0) cargar+=mediaList.length;
			p3.removeChildren();
			p3.addChild(loadContent(mediaList[cargar] as String));
			//l=new Loader();
			//p3.removeChildAt(0);
			//p3.addChild(l);
			//l.load(new URLRequest(mediaList[cargar] as String));
			
			// 1			
			cargar=current+1;
			while (cargar<0) cargar+=mediaList.length;
			p4.removeChildren();
			p4.addChild(loadContent(mediaList[cargar] as String));			
			//l=new Loader();
			//p4.removeChildAt(0);
			//p4.addChild(l);
			//l.load(new URLRequest(mediaList[cargar] as String));
			
			// 2			
			cargar=current+2;
			while (cargar<0) cargar+=mediaList.length;
			p5.removeChildren();
			p5.addChild(loadContent(mediaList[cargar] as String));
			//l=new Loader();
			//p5.removeChildAt(0);
			//p5.addChild(l);
			//l.load(new URLRequest(mediaList[cargar] as String));
		}
		
	}
	
}
