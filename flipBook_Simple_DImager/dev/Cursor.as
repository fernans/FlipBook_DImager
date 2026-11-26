package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	
	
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
			refx=this.x-e.stageX;
			refy=this.y-e.stageY;
			stage.addEventListener(MouseEvent.MOUSE_MOVE, mover);
			addEventListener(MouseEvent.MOUSE_UP, soltar);
		}
		
		public function mover(e:MouseEvent) {
			this.x=e.stageX+refx;
			this.y=e.stageY+refy;
		}
		
		public function soltar(e:MouseEvent) {
			this.x=e.stageX+refx;
			this.y=e.stageY+refy;
			stage.removeEventListener(MouseEvent.MOUSE_MOVE, mover);
			removeEventListener(MouseEvent.MOUSE_UP, soltar);
		}
		
	}
	
}
