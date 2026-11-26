package  {
	
	import flash.display.MovieClip;
        import flash.display.LoaderInfo;
        import flash.events.Event;
		import flash.events.MouseEvent;
		import flash.events.NetStatusEvent;
        import flash.media.Video;
        import flash.net.NetStream;
        import flash.net.NetConnection;
		import flash.events.AsyncErrorEvent;
		import flash.media.SoundTransform;
		import com.greensock.TweenNano;
	
	public class FvideoFullPause extends Fvideo {
		
		//public var ns:NetStream;
		//public var video:Video;
		
		public function FvideoFullPause() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		/*
		override public function init(e:Event) {
			removeEventListener(Event.ADDED_TO_STAGE,init);
			trace("FvideoFullPause init");
			
			var nc:NetConnection = new NetConnection();
			nc.connect(null);
			ns = new NetStream(nc);
			ns.client=this;
			ns.addEventListener(AsyncErrorEvent.ASYNC_ERROR, asyncErrorEventHandler);
			ns.addEventListener(NetStatusEvent.NET_STATUS, statusHandler);
		
			ns.soundTransform=new SoundTransform(0);
		}
		//*/
		
		override public function onMetaData(infoObject:Object):void {
			if (video==null) {
				video = new Video(stage.stageWidth, stage.stageHeight);
				addChild(video);
				video.attachNetStream(ns);
				ns.seek(0);
				ns.soundTransform=new SoundTransform(1);
			}
		}
		
		/*
		public function asyncErrorEventHandler(event:AsyncErrorEvent):void {
			// ignore
		}
		//*/
		
		override public function statusHandler(e:NetStatusEvent) {
			switch (e.info.code) {
				case "NetStream.Play.Stop" : {
					//Playback has stopped.
					//ns.seek(0); // rewind
					//ns.play(0);
				}
			}
		}
		
		/*
		public function getFilename(withExtension:Boolean):String {
		 	var filename:String;
		  	var myUrl:String = unescape(LoaderInfo(this.loaderInfo).url);
			var mainUrl:String = unescape(LoaderInfo(this.loaderInfo).loaderURL);
		  	if (withExtension) {
				  filename = myUrl.substring(mainUrl.lastIndexOf("/")+1, myUrl.length);
		  	} else {
				  filename = myUrl.substring(mainUrl.lastIndexOf("/")+1, myUrl.lastIndexOf("."));
		  	}
		  	return filename;
		}

		override public function videoPlay() {
			TweenNano.delayedCall(2,postVideoPlay);
		}
		
		public function postVideoPlay() {
			ns.seek(0);
			ns.play(getFilename(false)+".flv");
			ns.soundTransform=new SoundTransform(1);
		}
		//*/

	}
	
}
