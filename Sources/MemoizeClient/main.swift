import Memoize
import SwiftUI

//extension Bar {
//	@Entry var foo: String = ""
//}

struct Bar: Codable {}


@Memoize(.disk("stations"))
func getStations() async -> Bar
{
	Bar()
}
