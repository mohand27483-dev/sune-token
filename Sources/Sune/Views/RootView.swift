import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: AccountStore
    @State private var showSettings = false
    @AppStorage("footerHandle") private var handle = "@sune"

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red:0.05,green:0.05,blue:0.07), .black], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 14) {
                        header
                        if store.accounts.isEmpty { empty } else {
                            ForEach(store.accounts) { a in AccountCard(account: a) }
                        }
                        Footer(handle: handle)
                    }.padding()
                }
            }
            .navigationBarHidden(true)
            .safeAreaInset(edge: .bottom) { bottomBar }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
    }

    private var header: some View {
        HStack {
            Image("logo").resizable().scaledToFit().frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text("Sune").font(.title2.bold())
                Text("Discord Token Vault").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "slider.horizontal.3")
                    .padding(10).background(.ultraThinMaterial, in: Circle())
            }
        }.padding(.vertical, 8)
    }

    private var empty: some View {
        VStack(spacing: 12) {
            Image(systemName: "key.horizontal").font(.system(size: 44)).foregroundStyle(.secondary)
            Text("لا توجد حسابات").font(.headline)
            Text("أضف حسابك الأول من الزر بالأسفل").font(.footnote).foregroundStyle(.secondary)
        }.padding(.top, 80)
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            Button { Task { await store.add() } } label: {
                Label("إضافة حساب", systemImage: "plus")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            Button { Task { await store.refreshAll() } } label: {
                Image(systemName: "arrow.clockwise").padding(14).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding().background(.black.opacity(0.6))
        .disabled(store.busy).opacity(store.busy ? 0.6 : 1)
    }
}

struct Footer: View {
    let handle: String
    var body: some View {
        HStack(spacing: 4) {
            Text("حقوق").foregroundStyle(.secondary)
            Text(handle).bold()
        }.font(.caption2).padding(.top, 24)
    }
}
