package reflect.com.mole.app.map
{
    public class MapManager extends Reflect
    {
        
        private static var _inst:*;
        
        public function MapManager()
        {
            super("com.mole.app.map.MapManager");
        }
        
        public static function inst() : *
        {
            if(!_inst)
            {
                _inst = new MapManager();
            }
            return _inst;
        }
        
        public static function enterMap(param1:uint, param2:int = 0, param3:Boolean = true, param4:Boolean = true) : Boolean
        {
            return inst().call("enterMap",param1,param2,param3,param4);
        }
    }
}

