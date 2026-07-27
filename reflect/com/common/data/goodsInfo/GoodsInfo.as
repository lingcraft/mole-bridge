package reflect.com.common.data.goodsInfo
{
    public class GoodsInfo extends Reflect
    {
        
        private static var _inst:*;
        
        public function GoodsInfo()
        {
            super("com.common.data.goodsInfo.GoodsInfo");
        }
        
        public static function inst() : *
        {
            if(!_inst)
            {
                _inst = new GoodsInfo();
            }
            return _inst;
        }
        
        private static function getItem(param1:uint) : Object
        {
            return inst().call("getInfoById",param1);
        }
        
        public static function getItemInfo(param1:uint) : String
        {
            return JSON.stringify(getItem(param1));
        }
        
        public static function getItemName(param1:uint) : String
        {
            return getItem(param1)["name"];
        }
        
        public static function getItemFullURL(param1:uint) : String
        {
            return inst().call("GetFullURLByItemId",param1);
        }
    }
}

