package
{
    import flash.display.Sprite;
    import flash.events.Event;
    import flash.events.IOErrorEvent;
    import flash.events.ProgressEvent;
    import flash.events.SecurityErrorEvent;
    import flash.events.TimerEvent;
    import flash.net.Socket;
    import flash.net.URLLoader;
    import flash.net.URLRequest;
    import flash.utils.Timer;
    import reflect.com.common.Alert.Alert;
    import reflect.com.common.data.goodsInfo.GoodsInfo;
    import reflect.com.mole.app.map.MapManager;
    import reflect.com.logic.switchMapLogic.switchMapLogic;

    public class BridgeDLL extends Sprite
    {

        private static const HOST:String = "127.0.0.1";

        private static var PORT:int = 10001;

        private static const RECONNECT_MS:int = 1500;

        private static const SEND_PREFIX:String = "S ==>";

        private static const RECV_PREFIX:String = "R <==";

        private static var sock:Socket = null;

        private static var recvBuf:String = "";

        private static var reconnectTimer:Timer = null;

        private static var zeroSpaceNum:int = 0;

        private static var _injectBase:String = null;

        private static var _discoverDone:Boolean = false;

        public function BridgeDLL()
        {
            super();
            try {
                deferredDiscover();
            } catch (e:Error) {
                if (!_discoverDone) { _discoverDone = true; discoverPort(); }
            }
        }

        // 若 loaderInfo.url 已就绪立即发现端口；否则延迟到 loaderInfo 就绪。
        // 注意：文档类构造函数在 LoaderInfo 的 INIT 阶段执行，此时 INIT 可能已派发过收不到，
        // 故监听 COMPLETE（一定在构造后派发）并加 Timer(0) 兜底，避免事件错过导致永不发现。
        private function deferredDiscover():void
        {
            if (loaderInfo != null && loaderInfo.url != null && loaderInfo.url.length > 0) {
                _discoverDone = true;
                discoverPort();
                return;
            }
            loaderInfo.addEventListener(Event.COMPLETE, onLoaderInfoReady);
            loaderInfo.addEventListener(Event.INIT, onLoaderInfoReady);
            var t:Timer = new Timer(0, 1);
            t.addEventListener(TimerEvent.TIMER, onLoaderInfoReady);
            t.start();
        }

        // loaderInfo 就绪后再做端口发现（此时 url 一定已填充）
        private function onLoaderInfoReady(e:Event):void
        {
            if (_discoverDone) return;
            _discoverDone = true;
            try {
                loaderInfo.removeEventListener(Event.INIT, onLoaderInfoReady);
                loaderInfo.removeEventListener(Event.COMPLETE, onLoaderInfoReady);
            } catch (e:Error) { }
            discoverPort();
        }

        // 从完整 URL 解析出 "http://host:port" 基址
        private static function parseBase(url:String):String
        {
            if (url == null || url.length == 0) return null;
            var i:int = url.indexOf("://");
            if (i < 0) return null;
            var rest:String = url.substring(i + 3);
            var slash:int = rest.indexOf("/");
            var hostport:String = slash >= 0 ? rest.substring(0, slash) : rest;
            if (hostport.length == 0) return null;
            return url.substring(0, i + 3) + hostport;
        }

        // 命令桥端口发现（多客户端隔离）：
        // 从 loaderInfo.url 解析注入服务器基址，GET /cmd-port 取真实端口。
        // loaderInfo.url 始终指向从本注入服务加载的 Client.swf，故基址一定为本实例注入服务器。
        private function discoverPort():void
        {
            var url:String = null;
            try { url = loaderInfo.url; } catch (e:Error) { url = null; }
            _injectBase = parseBase(url);
            // HTTP 发现
            if (_injectBase != null) {
                var req:URLRequest = new URLRequest(_injectBase + "/cmd-port");
                var ul:URLLoader = new URLLoader();
                ul.addEventListener(Event.COMPLETE, function (e:Event):void {
                    var sp:int = int(String(ul.data));
                    if (sp > 0) PORT = sp;
                    startSocket();
                });
                ul.addEventListener(IOErrorEvent.IO_ERROR, function (e:IOErrorEvent):void {
                    remoteLog("cmdport IOERR " + e.text);
                    startSocket();  // 回退默认 10001
                });
                ul.addEventListener(SecurityErrorEvent.SECURITY_ERROR, function (e:SecurityErrorEvent):void {
                    remoteLog("cmdport SECERR " + e.text);
                    startSocket();
                });
                try { ul.load(req); } catch (e:Error) { remoteLog("cmdport loadErr " + e.message); startSocket(); }
            } else {
                startSocket();  // loaderInfo.url 为空（loadBytes 且无参数），回退默认
            }
        }

        // 诊断回传：把内部状态 GET 到注入服务器的 /log，由 bridge.py 打印
        private static function remoteLog(msg:String):void
        {
            try {
                if (_injectBase == null) return;
                var ul:URLLoader = new URLLoader();
                ul.load(new URLRequest(_injectBase + "/log?m=" + encodeURIComponent(msg)));
            } catch (e:Error) { }
        }

        private static function startSocket() : Boolean
        {
            sock = new Socket();
            sock.addEventListener(Event.CONNECT,onConnect);
            sock.addEventListener(Event.CLOSE,onClose);
            sock.addEventListener(IOErrorEvent.IO_ERROR,onIoError);
            sock.addEventListener(SecurityErrorEvent.SECURITY_ERROR,onSecurityError);
            sock.addEventListener(ProgressEvent.SOCKET_DATA,onData);
            doConnect();
            return true;
        }

        private static function doConnect() : void
        {
            try
            {
                if(sock != null && !sock.connected)
                {
                    sock.connect(HOST,PORT);
                }
            }
            catch(e:Error)
            {
                scheduleReconnect();
            }
        }

        private static function scheduleReconnect() : void
        {
            if(reconnectTimer != null && reconnectTimer.running)
            {
                return;
            }
            reconnectTimer = new Timer(RECONNECT_MS,1);
            reconnectTimer.addEventListener(TimerEvent.TIMER,function(te:TimerEvent):void
            {
                doConnect();
            });
            reconnectTimer.start();
        }

        private static function onConnect(e:Event) : void
        {
            recvBuf = "";
            response("ready");
        }

        private static function onClose(e:Event) : void
        {
            scheduleReconnect();
        }

        private static function onIoError(e:IOErrorEvent) : void
        {
            remoteLog("socket IOERR port=" + PORT + " " + e.text);
            scheduleReconnect();
        }

        private static function onSecurityError(e:SecurityErrorEvent) : void
        {
            remoteLog("socket SECERR port=" + PORT + " " + e.text);
            scheduleReconnect();
        }

        private static function onData(e:ProgressEvent) : void
        {
            var nl:int = 0;
            var line:String = null;
            var chunk:String = sock.readUTFBytes(sock.bytesAvailable);
            recvBuf += chunk;
            while(true)
            {
                nl = recvBuf.indexOf(String.fromCharCode(1));
                if(nl < 0)
                {
                    break;
                }
                line = recvBuf.substring(0, nl);
                recvBuf = recvBuf.substring(nl + 1);
                dispatch(line);
            }
        }

        private static function response(text:String) : void
        {
            try
            {
                if(sock != null && sock.connected)
                {
                    sock.writeUTFBytes(RECV_PREFIX + text + String.fromCharCode(1));
                    sock.flush();
                }
            }
            catch(e:Error)
            {
            }
        }

        private static function handleMsg(msg:String) : String
        {
            zeroSpaceNum = zeroSpaceNum % 2 + 1;
            var out:String = "";
            var i:int = 0;
            while(i < zeroSpaceNum)
            {
                out += String.fromCharCode(8203);
                i++;
            }
            return msg + out;
        }

        private static function dispatch(line:String) : void
        {
            var raw:String = null;
            var cmd:String = null;
            var args:String = null;
            var mapId:int = 0;
            var mapType:int = 0;
            var data:Array = null;
            var msg:String = null;
            var i:int = 0;
            var itemId:int = 0;
            var itemNum:int = 0;
            var itemName:String = null;
            var itemInfo:String = null;
            var prefix:String = null;
            var suffix:String = null;
            raw = line;
            if(raw == "" || raw == "none")
            {
                return;
            }
            if(raw.indexOf(SEND_PREFIX) == 0)
            {
                raw = raw.substr(SEND_PREFIX.length);
            }
            response("echo|" + raw);
            try
            {
                cmd = raw.split("|")[0];
                args = raw.indexOf("|") >= 0 ? raw.substr(raw.indexOf("|") + 1) : "";
                if(cmd == "alertMsg")
                {
                    Alert.smileAlert(handleMsg(args));
                }
                else if(cmd == "enterMap")
                {
                    data = args.split(",");
                    mapId = int(data[0]);
                    mapType = int(data[1]);
                    MapManager.enterMap(mapId, mapType);
                }
                else if(cmd == "switchMap")
                {
                    data = args.split(",");
                    mapId = int(data[0]);
                    mapType = int(data[1]);
                    switchMapLogic.switchMap(mapId, mapType);
                }
                else if(cmd == "alertReward")
                {
                    data = args.split("|");
                    prefix = data[0] ? data[0] : "恭喜你获得";
                    suffix = data[1] ? data[1] : "已经放入你的百宝箱中咯！";
                    data = data[2].split(",");
                    msg = prefix;
                    i = 0;
                    while(i + 1 < data.length)
                    {
                        itemId = int(data[i]);
                        itemNum = int(data[i + 1]);
                        itemName = GoodsInfo.getItemName(itemId);
                        msg += itemNum + "个" + itemName + "，";
                        i += 2;
                    }
                    msg += suffix;
                    Alert.smileAlert(handleMsg(msg));
                }
                else if(cmd == "getItemInfo")
                {
                    itemId = int(args);
                    itemInfo = GoodsInfo.getItemInfo(itemId);
                    response("getItemInfo|" + itemInfo);
                }
            }
            catch(e:Error)
            {
                response("err|" + raw + " : " + e.message);
            }
        }
    }
}

