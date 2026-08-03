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
        
        private static function getItem(itemId:uint) : Object
        {
            return inst().call("getInfoById",itemId);
        }
        
        public static function getItemInfo(itemId:uint) : String
        {
            return JSON.stringify(getItem(itemId));
        }
        
        public static function getItemName(itemId:uint) : String
        {
            return getItem(itemId)["name"];
        }
        
        public static function getItemFullURL(itemId:uint) : String
        {
            return inst().call("GetFullURLByItemId",itemId);
        }
    }
}

