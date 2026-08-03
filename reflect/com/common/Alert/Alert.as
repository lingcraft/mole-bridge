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
        
        public static function smileAlert(msg:String, buttonType:String = "iknow") : void
        {
            inst().call("smileAlart",msg,null,buttonType);
        }
        
        public static function angryAlert(msg:String, buttonType:String = "iknow") : void
        {
            inst().call("angryAlart",msg,null,buttonType);
        }
        
        public static function imagesAlert(msg:String, path:String, buttonType:String = "iknow") : void
        {
            inst().call("imagesAlert",msg,path,null,buttonType);
        }
        
        public static function itemIconAlert(itemID:uint, msg:String = "", buttonType:String = "iknow") : void
        {
            inst().call("getIconByID_Alart",itemID,msg,null,buttonType);
        }
    }
}

