package
{
    import flash.system.ApplicationDomain;
    
    public class Reflect
    {
        
        private var _class:Class;
        
        private var _className:String;
        
        private var _isInit:Boolean = false;
        
        public function Reflect(param1:String)
        {
            super();
            this._className = param1;
        }
        
        public function getClass() : Class
        {
            if(!this._className)
            {
                return null;
            }
            if(!this._isInit)
            {
                try
                {
                    this._class = ApplicationDomain.currentDomain.getDefinition(this._className) as Class;
                    this._isInit = true;
                }
                catch(e:Error)
                {
                    return null;
                }
            }
            return this._class;
        }
        
        public function call(param1:String, ... rest) : *
        {
            var _loc3_:Object = this.getClass();
            if(Boolean(_loc3_) && Boolean(_loc3_[param1]) && typeof _loc3_[param1] === "function")
            {
                try
                {
                    return _loc3_[param1].apply(_loc3_,rest);
                }
                catch(e:Error)
                {
                }
            }
            return undefined;
        }
        
        public function getVariable(param1:String) : *
        {
            var _loc2_:Object = this.getClass();
            if(_loc2_)
            {
                try
                {
                    return _loc2_[param1];
                }
                catch(e:Error)
                {
                }
            }
            return undefined;
        }
        
        public function setVariable(param1:String, param2:*) : void
        {
            var _loc3_:Object = this.getClass();
            if(_loc3_)
            {
                try
                {
                    _loc3_[param1] = param2;
                }
                catch(e:Error)
                {
                }
            }
        }
    }
}

