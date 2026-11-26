package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.geom.Point;
	import flash.display.InteractiveObject;
	
	public class Cruceta extends MovieClip {
		
		public var targetX:Number=0;
		public var targetY:Number=0;
		private var activa:Boolean=false;
		
		public function Cruceta() {
			// constructor code
			addEventListener(Event.ENTER_FRAME,frame);
		}
		
		public function frame(e:Event) {
			if (activa) {
				x=(x+targetX)/2;
				y=(y+targetY)/2;
			} else snap();
			if (visible) {
				if (!(parent as FotosHaz).calibrando) {
						dispatch(new MouseEvent(MouseEvent.MOUSE_MOVE,true,false,x,y,null,false,false,false,true));
				}
				if (!activa) { //notificar cuando se alcance el ultimo target
					if (Math.abs(x-targetX)<=2) {
						// mouse up (de verdad)
						visible=false;
						if (!(parent as FotosHaz).calibrando) dispatch(new MouseEvent(MouseEvent.MOUSE_UP,true,false,x,y,null,false,false,false,false));
						if (!(parent as FotosHaz).calibrando) dispatch(new MouseEvent(MouseEvent.CLICK, true,false,x,y,null,false,false,false,false));
					}
				}
			}
		}
		
		public function snap() {
			x=targetX;
			y=targetY;
		}
		
		
		public function setVisible(vis:Boolean) {
			if (activa && !vis) {
				// mouse up (release)
				activa=false;
			} else if (!activa && vis) {
				// mouse down (press)
				snap();
				visible=true;
				if (!(parent as FotosHaz).calibrando) dispatch(new MouseEvent(MouseEvent.MOUSE_DOWN,true,false,x,y,null,false,false,false,true));
			}
			activa=vis;
		}
		
		public function dispatch(ev:MouseEvent) {
			(parent as FotosHaz).media.dispatchEvent(ev);
			/*
			var p:Point=new Point(ev.localX,ev.localY);
			var objs:Array=stage.getObjectsUnderPoint(p);
			var ob:InteractiveObject=null;
			for (var i:int=objs.length-1;i>=0;i--) {
				if (objs[i] is InteractiveObject) ob=objs[i] as InteractiveObject;
				else ob=(objs[i].parent) as InteractiveObject;
				if (ob is Cruceta) {ob=null;continue;}	//ignorar el cursor (Cruceta)
				p=ob.globalToLocal(p);
				ev.localX=p.x;
				ev.localY=p.y;
				ob.dispatchEvent(ev);
				break; // solo al de primer plano
			}
			if (ob==null) {//llegamos al stage
				stage.dispatchEvent(ev);
			}
			//*/
		}

	}
	
}
