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
        
        public static function enterMap(mapId:uint, mapType:uint = 0, isJump:Boolean = true, isTaskJump:Boolean = true) : Boolean
        {
            return inst().call("enterMap",mapId,mapType,isJump,isTaskJump);
        }
    }
}

