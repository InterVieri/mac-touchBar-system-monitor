import Cocoa

// 入口：建应用、设代理、跑起来。
// 应用包里没有主界面文件，系统不会替这个程序把代理设上，所以在这里自己设；设不上，启动后的那几步一步都不会执行。
let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.run()
