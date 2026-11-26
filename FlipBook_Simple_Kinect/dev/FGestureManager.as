package  {
	
	import com.as3nui.nativeExtensions.air.kinect.*;
	import com.as3nui.nativeExtensions.air.kinect.events.*;
	import com.as3nui.nativeExtensions.air.kinect.events.UserEvent;
	import com.as3nui.nativeExtensions.air.kinect.data.User;
	import com.as3nui.nativeExtensions.air.kinect.data.SkeletonBone;
	import com.as3nui.nativeExtensions.air.kinect.data.SkeletonJoint;
	import flash.events.EventDispatcher;
	import flash.events.Event;
	import flash.utils.Dictionary;
	
	public class FGestureManager extends EventDispatcher{

		public function FGestureManager() {
			// constructor code
		}
		
		private var gestures:Array=new Array();
		
		public function add(u:User, hand:String, dirRight:Boolean) {
			var g:FSwipe=new FSwipe(u.userID, hand,dirRight);
			g.addEventListener(dirRight?FSwipe.SWAP_EVENT_RIGHT:FSwipe.SWAP_EVENT_LEFT,gestureEvent);
			if (gestures[u.userID]==null) {
				gestures[u.userID]=new Dictionary();
			}
			var key:String=hand+":"+dirRight
			gestures[u.userID][key]=g;
		}
		
		public function remove(u:User) {
			gestures[u.userID]=null;
		}
		
		public function update(users:Vector.<User>) {
			var d:Dictionary;
			var g:FSwipe;
			var u:User;
			for (var i=0;i<users.length;i++) {
				u=(users[i] as User);
				if (u!=null) {
					d=(gestures[u.userID] as Dictionary);
					if (d!=null) {
						for each (var value in d) {
							g=(value as FSwipe)
							if (g!=null) g.update(u);
						}
					}
				}
			}
		}
		
		private function gestureEvent(e:Event) {
			//trace("GESTURE EVENT:  "+(e.target as FSwipe).handName+" > "+e.type+"   ("+(e.target as FSwipe).userId+")");
			this.dispatchEvent(e);
		}

	}
	
}
