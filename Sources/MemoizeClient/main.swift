import Memoize
import SwiftUI

//extension Bar {
//	@Entry var foo: String = ""
//}

struct Bar {}


@Memoize(.disk("stations"))
func getStations() async -> Bar
{
	Bar()
}


func foo() {
	let _ = DiskMemoizer<String>(location: .disk(""))
}
