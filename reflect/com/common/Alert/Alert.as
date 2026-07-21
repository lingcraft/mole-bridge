package reflect.com.common.Alert
{
    public class Alert extends Reflect
    {
        
        private static var _inst:*;
        
        public function Alert()
        {
            super("com.common.Alert.Alert");
        }
        
        public static function inst() : *
        {
            if(!_inst)
            {
                _inst = new Alert();
            }
            return _inst;
        }
        
        public static function smileAlert(param1:String, param2:String = "iknow") : void
        {
            inst().call("smileAlart",param1,null,param2);
        }
        
        public static function angryAlert(param1:String, param2:String = "iknow") : void
        {
            inst().call("angryAlart",param1,null,param2);
        }
        
        public static function imagesAlert(param1:String, param2:String, param3:String = "iknow") : void
        {
            inst().call("imagesAlert",param1,param2,null,param3);
        }
        
        public static function itemIconAlert(param1:uint, param2:String = "", param3:String = "iknow") : void
        {
            inst().call("getIconByID_Alart",param1,param2,null,param3);
        }
    }
}

