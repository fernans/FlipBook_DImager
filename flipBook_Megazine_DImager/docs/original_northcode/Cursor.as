package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.geom.Point;
	
	
	public class Cursor extends MovieClip {
		
		private var refx:Number, refy:Number;
		
		public function Cursor() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
			addEventListener(MouseEvent.MOUSE_DOWN, pulsar);
		}
		
		public function pulsar(e:MouseEvent) {
			refx=e.stageX;
			refy=e.stageY;
			stage.addEventListener(MouseEvent.MOUSE_MOVE, mover);
			addEventListener(MouseEvent.MOUSE_UP, soltar);
		}
		
		public function mover(e:MouseEvent) {
			var p:Point=new Point(e.stageX, e.stageY);
			p=parent.globalToLocal(p);
			this.x=p.x;
			this.y=p.y;
		}
		
		public function soltar(e:MouseEvent) {
			var p:Point=new Point(e.stageX, e.stageY);
			p=parent.globalToLocal(p);
			this.x=p.x;
			this.y=p.y;
			stage.removeEventListener(MouseEvent.MOUSE_MOVE, mover);
			removeEventListener(MouseEvent.MOUSE_UP, soltar);
			(parent as FotosHaz).fUpdateCursorPos(e);
		}
		
	}
	
}
