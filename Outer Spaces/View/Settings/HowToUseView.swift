import SwiftUI

struct HowToUseView: View {
    @ObservedObject var focusViewModel: FocusViewModel
    @ObservedObject var spacesViewModel: SpacesViewModel

    var body: some View {
        VStack {
            HStack {
                if let appIcon = NSImage(named: "AppIcon") {
                    Image(nsImage: appIcon)
                        .resizable()
                        .frame(width: 100, height: 100)
                }
                VStack(alignment: .leading) {
                    Text("Outer Spaces")
                        .font(.title)
                    Text("Version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")
                    Text("Developed by Lospi")
                    Text("Contact: admin@lospi.dev")
                }
            }

            VStack(alignment: .leading) {
                Text("How to Use")
                    .font(.title)
                    .padding()
                Text("1. Open the app and fetch the current available spaces (Desktops) (Only required on the first time or when new spaces are added)")
                Text("2. Create a focus preset for each focus mode that you with to use")
                Text("3. Assign the desired spaces to the focus preset")
                Text("4. \(SpaceControlPermission.instructions) Allow Automation for System Events when prompted.")
                Text("5. Open System Settings, Keyboard, Shortcuts, and enable Space switching shortcuts for every space on Mission Control")
                    .fontWeight(.bold)
                Text("6. Switch to Focus on System Settings, and for each focus mode, assign the corresponding focus preset to the focus filter")
                Text("7. Enjoy!")
            }

            VStack {
                Text("For a complete guide, visit our video guide on YouTube")
                    .padding()
                Button("Open YouTube") {
                    NSWorkspace.shared.open(URL(string: "https://www.youtube.com/watch?v=DTPDoeVhLaQ")!)
                }
            }
        }
    }
}
