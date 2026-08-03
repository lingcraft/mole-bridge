package reflect.com.logic.switchMapLogic
{
    public class switchMapLogic extends Reflect
    {
        
        private static var _inst:*;
        
        public function switchMapLogic()
        {
            super("com.logic.switchMapLogic.switchMapLogic");
        }
        
        public static function inst() : *
        {
            if(!_inst)
            {
                _inst = new switchMapLogic();
            }
            return _inst;
        }
        
        public static function switchMap(mapId:uint, mapType:uint = 0) : void
        {
            inst().call("switchMapLogicHandler",mapId,true,mapType);
        }
    }
}

