package  {
	
	import com.as3nui.nativeExtensions.air.kinect.*;
	import com.as3nui.nativeExtensions.air.kinect.events.*;
	import com.as3nui.nativeExtensions.air.kinect.events.UserEvent;
	import com.as3nui.nativeExtensions.air.kinect.data.User;
	import com.as3nui.nativeExtensions.air.kinect.data.SkeletonBone;
	import com.as3nui.nativeExtensions.air.kinect.data.SkeletonJoint;
	import flash.events.EventDispatcher;
	import flash.events.Event;
	
	public class FSwipe extends EventDispatcher {
		
		public static const SWAP_EVENT_LEFT:String="FSWIPE_LEFT";
		public static const SWAP_EVENT_RIGHT:String="FSWIPE_RIGHT";
		
		public var handName:String=SkeletonJoint.RIGHT_HAND;
		public var dirRight:Boolean=true;
		public var userId:uint=0;
		
		private const time:Number=10;	// numero de frames maximo permitido, para continuar esperando alcanzar siguiente fase
		private const dist:Number=0.3;	// distancia necesaria a recorrer (dentro del tiempo) para considerarse Swipe
		private const frontMargin:Number=0.30;	// distancia que la mano tiene que estar delante del cuerpo (en m)
		
		private var fase:Number=0;	// 0=no iniciado, 1=iniciado, 2=completado
		private var frame:Number=0;	// tiempo dentro de fase (en exceso, gesto cancelado)
		
		private var posX:Number=0;	// posicion de inicio del gesto
		private var posY:Number=0;	// posicion de inicio del gesto

		public function FSwipe(userId:uint, hand:String, dirRight:Boolean) {
			// constructor code
			this.userId=userId;
			if (hand!=null) this.handName=hand;
			this.dirRight=dirRight;
		}
		
		public function update(u:User) {
			if (u.userID!=this.userId) return;	// no actualizar si no es el usuario correspondiente
			var hand:SkeletonJoint=u.skeletonJoints[u.skeletonJointNameIndices[handName]];
			if (fase==0) {	// no iniciado
				// esperar a que la mano esté por delante del cuerpo
				if (hand.position.worldRelative.z < (u.torso.position.worldRelative.z-frontMargin)) {
					// iniciar fase 1 (dentro del gesto)
					fase=1;
					frame=time;
					posX=hand.position.worldRelative.x;
					posY=hand.position.worldRelative.y;
				}
			} else if (fase==1) {	// dentro del gesto
				// comprobar si se excedió el tiempo, o se perdió la condición de permanencia en la fase
				if (frame<=0 || hand.position.worldRelative.z>(u.torso.position.worldRelative.z-frontMargin)) {
					// reset: volver a detectar gesto desde el inicio
					fase=0;
				} else {
					// comprobar si se completó el gesto
					var dx:Number=(hand.position.worldRelative.x-posX);
					var dy:Number=(hand.position.worldRelative.y-posY);
					if (Math.abs(dx)>Math.abs(dy)) {	// principalmente, movimiento horizontal
						if (Math.abs(dx)>=dist) {	// recorrido suficiente
							var e:Event=null;
							if (dx>0 && dirRight) {
								e=new Event(SWAP_EVENT_RIGHT);
							} else if (dx<0 && !dirRight) {
								e=new Event(SWAP_EVENT_LEFT);
							}
							if (e!=null) this.dispatchEvent(e);
							fase=2;
							frame=time*2;	// fase 2, esperar para no solapar eventos
						} else {
							// no recorrido suficiente, o no suficientemente horizontal
							// seguir esperando
							frame--;
						}
					}
				}
				
			} else if (fase==2) {
				// esperar tiempo para evitar solapar eventos
				frame--;
				if (frame<=0) fase=0;	// volver a permitir reconocer un nuevo gesto
			}
		}

	}
	
}
