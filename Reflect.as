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
            var cls:Object = this.getClass();
            if(Boolean(cls) && Boolean(cls[param1]) && typeof cls[param1] === "function")
            {
                try
                {
                    return cls[param1].apply(cls,rest);
                }
                catch(e:Error)
                {
                }
            }
            return undefined;
        }
        
        public function getVariable(param1:String) : *
        {
            var cls:Object = this.getClass();
            if(cls)
            {
                try
                {
                    return cls[param1];
                }
                catch(e:Error)
                {
                }
            }
            return undefined;
        }
        
        public function setVariable(param1:String, param2:*) : void
        {
            var cls:Object = this.getClass();
            if(cls)
            {
                try
                {
                    cls[param1] = param2;
                }
                catch(e:Error)
                {
                }
            }
        }
    }
}

