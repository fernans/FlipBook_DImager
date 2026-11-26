package  {
	
	import flash.display.MovieClip;
	import flash.media.Video;
	import fl.controls.Slider;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.geom.Matrix;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import fl.events.SliderEvent;
	
	public class Sensor extends MovieClip {
		
		private var vid:Video=null;
		private var bm:BitmapData=null;
		private var active:Boolean=false;
		public var refR:uint=0;
		public var refG:uint=0;
		public var refB:uint=0;
		public var umbral:uint=64;
		private var flipH:Boolean=false;
		private var mt:Matrix;
		
		public function Sensor() {
			// constructor code
			gotoAndStop("off");
			//slider.visible=false;
			slider.visible=false;
			texto.visible=false;
			mark.visible=false;
		}
		
		public function setVideo(v:Video,m:Matrix) {
			if (v!=null) {
				vid=v;
				mt=m;
				bm=new BitmapData(vid.width,vid.height,false,0x000000);
				//vid.addEventListener(Event.ENTER_FRAME, update);
				slider.addEventListener(SliderEvent.CHANGE, updateUmbral);
				addEventListener(MouseEvent.CLICK, visibleUmbral);
			}
		}
		
		/*
		public function setEvents() {
			trace("sensor: setEvents");
			addEventListener(MouseEvent.CLICK, visibleUmbral);
			import flash.display.DisplayObjectContainer;
			var a:MovieClip = this;
			while (a!=null) {
				trace(a.name+" : "+a.enabled);
				a = (a.parent as MovieClip);
			}
			trace("---");
		}
		
		public function removeEvents() {
			trace("sensor: removeEvents");
			removeEventListener(MouseEvent.CLICK, visibleUmbral);
		}
		//*/
		
		public function updateUmbral(e:Event) {
			texto.text=slider.value.toString();
			umbral=slider.value;
		}
		
		public function visibleUmbral(e:Event) {
			//trace("sensor: visibleUmbral");
			slider.value=umbral;
			texto.text=slider.value.toString();
			texto.visible=!texto.visible;
			slider.visible=!slider.visible;
			mark.visible=!mark.visible;
		}
		
		
		public function setActive(a) {
			active=a;
			if (active) gotoAndStop("on") else gotoAndStop("off");
		}
		
		public function isActive() {
			return active;
		}
		
		public function setColorRef() {
			if (vid!=null) {
				bm.draw(vid,mt);
				var nx:Number=x;
				//if (flipH) x=vid.width-x;
				var col:uint=bm.getPixel(nx,y);
				refR=(col & 0xFF0000)>>16;
				refG=(col & 0x00FF00)>>8;
				refB=(col & 0x0000FF);
				//trace("col: "+col+" ("+x+", "+y+")    ref: "+refR+", "+refG+", "+refB);
			}
		}
		
		
		public function update(e:Event) {
			if (vid!=null) {
				bm.draw(vid,mt);
				var nx:Number=x;
				//if (flipH) x=vid.width-x;
				var col:uint=bm.getPixel(nx,y);
				var colR=(col & 0xFF0000)>>16;
				var colG=(col & 0x00FF00)>>8;
				var colB=(col & 0x0000FF);
				setActive(Math.abs(colR-refR)>umbral || Math.abs(colG-refG)>umbral || Math.abs(colB-refB)>umbral)
					
				//var distance=Math.abs(colR-refR)+Math.abs(colG-refG)+Math.abs(colB-refB);
				//if (distance>256) gotoAndStop("on") else gotoAndStop("off");
			}
		}
	}
	
}
