import SwiftUI

struct ContentView: View {
    @State private var showDiagnose = false

    var body: some View {
        NavigationStack {
            LandingView(showDiagnose: $showDiagnose)
                .navigationDestination(isPresented: $showDiagnose) {
                    DiagnoseView()
                }
        }
    }
}
