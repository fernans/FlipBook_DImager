package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import fl.transitions.Tween;
	import fl.motion.easing.Elastic;
	import fl.motion.easing.Linear;
	import flash.net.URLRequest;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flashx.textLayout.events.ModelChange;
	import flash.events.KeyboardEvent;
	import flash.media.SoundTransform;
	import flash.media.Sound;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	
	import de.mightypirates.megazine.MegaZine;
	
	public class Media extends MovieClip {
		
		private var relX:Number;
		private var relY:Number;
		private var origX:Number;
		private var origY:Number;
		public var long:Number=0.5;
		public var resetTime:Number=-1;
		private var resetTimer:Timer=null;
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
			addEventListener(MouseEvent.MOUSE_MOVE, soltar);
		}
		
		/*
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
				l=new Loader();
				p1.addChild(l);
				//l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				l.load(new URLRequest(mediaList[mediaList.length-2] as String));
				trace(mediaList[mediaList.length-2] as String);
				
				//ant.
				while (p2.numChildren>0) p2.removeChildAt(0);
				l=new Loader();
				p2.addChild(l);
				//l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				l.load(new URLRequest(mediaList[mediaList.length-1] as String));
				trace(mediaList[mediaList.length-1] as String);
				
				//central
				while (p3.numChildren>0) p3.removeChildAt(0);
				l=new Loader();
				p3.addChild(l);
				//l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				l.load(new URLRequest(mediaList[0] as String));
				trace(mediaList[0] as String);
				
				//sig.
				while (p4.numChildren>0) p4.removeChildAt(0);
				l=new Loader();
				p4.addChild(l);
				//l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				l.load(new URLRequest(mediaList[1] as String));
				trace(mediaList[1] as String);
				
				//sig.sig.
				while (p5.numChildren>0) p5.removeChildAt(0);
				l=new Loader();
				p5.addChild(l);
				//l.contentLoaderInfo.addEventListener(Event.COMPLETE, loaded);
				l.load(new URLRequest(mediaList[2] as String));
				trace(mediaList[2] as String);
			}
		}
		//*/
		
		/*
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
		//*/
		
		public function pulsar(e:MouseEvent) {
			//if (x==0) {
				relX=e.stageX-x;
				relY=e.stageY-y;
				origX=e.stageX;
				origY=e.stageY;
				pulsado=true;
				if (resetTimer!=null) resetTimer.stop();
			//}
		}
		
		public function soltar(e:MouseEvent) {
			//pulsado=false;
			if (resetTimer==null) {
				if (resetTime!=-1) {
					resetTimer=new Timer(resetTime*1000,1);
					resetTimer.addEventListener(TimerEvent.TIMER, reset);
				}
			}
			if (resetTimer!=null) resetTimer.start();
			// calcular distancia recorrida
			// para paso de pagina automatico
			var distancia:Number=Math.abs(origX-e.stageX);
			if (pulsado && distancia>(stage.stageWidth*long*(parent.parent).scaleX)) {
				pulsado=false;
				//salto pagina
				//var vel:Number=2*((stage.stageWidth-distancia)/stage.stageWidth);
				//vel=1;
				/*
				//silenciar central
				if ((p3.getChildAt(0) as Loader).loaderInfo.contentType=="application/x-shockwave-flash") {
					var temp:Fvideo=((p3.getChildAt(0) as Loader).content as Fvideo);
					if (temp!=null) {
						temp.ns.soundTransform=new SoundTransform(0);
						temp.ns.pause();
					}
				}
				//*/
				var mz:MegaZine=(parent.parent as FotosHaz).mz;
				if (e.stageX<origX) {
					// desplazar a izquierdas (next)
					trace("next");
					if (mz.currentPage>(mz.pageCount-3)) mz.gotoPage(3,true);
					mz.gotoNextPage();
					/*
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
					var l:Loader=new Loader();
					p5.addChild(l);
					l.load(new URLRequest(mediaList[cargar] as String));
					
					transicion=new Tween(this,"x",Linear.easeInOut,this.x+stage.stageWidth,0,vel,true);
					//*/
				} else {
					// desplazar a derechas (prev)
					trace("prev");
					if (mz.currentPage<3) mz.gotoPage(mz.pageCount-4,true);
					mz.gotoPreviousPage();
					/*
					m=p5.getChildAt(0) as MovieClip;
					if (m!=null) while (m.numChildren>0) m.removeChildAt(0);
					p5.removeChildAt(0);
					m=null; // perder referencia, para ayudar al GarbageCollector
					p5.addChild(p4.getChildAt(0));
					p4.addChild(p3.getChildAt(0));
					p3.addChild(p2.getChildAt(0));
					p2.addChild(p1.getChildAt(0));
					
					current--;
					if (current<0) current+=mediaList.length;
					cargar=current-2;
					while (cargar<0) cargar+=mediaList.length;
					l=new Loader();
					p1.addChild(l);
					l.load(new URLRequest(mediaList[cargar] as String));
					
					transicion=new Tween(this,"x",Linear.easeInOut,this.x-stage.stageWidth,0,vel,true);
					//*/
				}
				/*
				// aplicar volumen al nuevo central
				if ((p3.getChildAt(0) as Loader).loaderInfo.contentType=="application/x-shockwave-flash") {
					temp=((p3.getChildAt(0) as Loader).content as Fvideo);
					if (temp!=null) {
						temp.ns.soundTransform=new SoundTransform(1);
						temp.videoPlay();
						//temp.ns.seek(0);
						//temp.ns.play();
					}
				}
				//*/
			} else {
				// deshacer traslacion
				//transicion=new Tween(this,"x",Linear.easeOut,this.x,0,1,true);
			}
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
		
		public function reset(e:Event) {		
			((parent.parent as FotosHaz).mz).gotoPage(3,true);
			//((parent.parent as FotosHaz).mz).gotoFirstPage(true); //instant
			/*
			current=0;
			var cargar:int;
			var l:Loader;
			var m:MovieClip;
			// -2			
			cargar=current-2;
			while (cargar<0) cargar+=mediaList.length;
			l=new Loader();
			p1.removeChildAt(0);
			p1.addChild(l);
			l.load(new URLRequest(mediaList[cargar] as String));
			// -1			
			cargar=current-1;
			while (cargar<0) cargar+=mediaList.length;
			l=new Loader();
			p2.removeChildAt(0);
			p2.addChild(l);
			l.load(new URLRequest(mediaList[cargar] as String));
			// central			
			cargar=current;
			while (cargar<0) cargar+=mediaList.length;
			l=new Loader();
			p3.removeChildAt(0);
			p3.addChild(l);
			l.load(new URLRequest(mediaList[cargar] as String));
			// 1			
			cargar=current+1;
			while (cargar<0) cargar+=mediaList.length;
			l=new Loader();
			p4.removeChildAt(0);
			p4.addChild(l);
			l.load(new URLRequest(mediaList[cargar] as String));
			// 2			
			cargar=current+2;
			while (cargar<0) cargar+=mediaList.length;
			l=new Loader();
			p5.removeChildAt(0);
			p5.addChild(l);
			l.load(new URLRequest(mediaList[cargar] as String));
			//*/
		}
	}
	
}
