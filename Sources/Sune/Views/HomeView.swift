import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: Store
    @State private var showInject = false
    @State private var showNewFolder = false
    @State private var newName = ""
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        hero
                        folderStrip
                        content
                        BrandFooter()
                    }.padding(.horizontal, 16).padding(.bottom, 90)
                }
            }
            .navigationBarHidden(true)
            .safeAreaInset(edge: .bottom) { bar }
            .sheet(isPresented: $showInject) {
                if let id = store.selected { InjectView(folderID: id).environmentObject(store) }
            }
            .sheet(isPresented: $showSettings) { SettingsView().environmentObject(store) }
            .alert("قسم جديد", isPresented: $showNewFolder) {
                TextField("اسم القسم", text: $newName)
                Button("إضافة") { store.addFolder(newName); newName = "" }
                Button("إلغاء", role: .cancel) { newName = "" }
            }
        }
    }

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            Image("banner").resizable().scaledToFill()
                .frame(height: 190).frame(maxWidth: .infinity).clipped()
                .overlay(LinearGradient(colors: [.clear, Theme.ink.opacity(0.9)], startPoint: .center, endPoint: .bottom))
            VStack(alignment: .leading, spacing: 4) {
                Text("SUNE").font(.system(size: 30, weight: .black)).tracking(4)
                Text("خزنة توكنات ديسكورد").font(.caption).foregroundStyle(Theme.ember)
            }.padding(16)
        }
        .frame(height: 190)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(alignment: .topTrailing) {
            Button { showSettings = true } label: {
                Image(systemName: "gearshape.fill").padding(10)
                    .background(.ultraThinMaterial, in: Circle())
            }.padding(12).buttonStyle(Pressable())
        }
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Theme.crimson.opacity(0.35)))
    }

    private var folderStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(store.folders) { f in
                    Button { withAnimation(.snappy) { store.selected = f.id } } label: {
                        HStack(spacing: 7) {
                            Image(systemName: f.icon).font(.caption2)
                            Text(f.name).font(.subheadline.weight(.semibold))
                            Text("\(store.entries(f.id).count)").font(.caption2)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(.white.opacity(0.15), in: Capsule())
                        }
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(store.selected == f.id ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(Theme.surface))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(store.selected == f.id ? .clear : Theme.stroke))
                    }.buttonStyle(Pressable())
                }
                Button { showNewFolder = true } label: {
                    Image(systemName: "plus").padding(10).background(Theme.surface, in: Circle())
                        .overlay(Circle().stroke(Theme.stroke))
                }.buttonStyle(Pressable())
            }.padding(.vertical, 2)
        }
    }

    private var content: some View {
        Group {
            if let f = store.folders.first(where: { $0.id == store.selected }) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(f.name).font(.title3.bold())
                        Spacer()
                        Button { store.copyAll(f.id) } label: {
                            Label("نسخ الكل", systemImage: "doc.on.clipboard").font(.caption)
                        }
                        Menu {
                            Button("إعادة تسمية") {
                                newName = f.name; showNewFolder = true
                            }
                            Button("حذف القسم", role: .destructive) { store.deleteFolder(f) }
                        } label: { Image(systemName: "ellipsis") }
                    }
                    if store.entries(f.id).isEmpty {
                        VStack(spacing: 10) {
                            Image("portrait").resizable().scaledToFit().frame(height: 210)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.crimson.opacity(0.3)))
                            Text("لا توجد توكنات").font(.headline)
                            Text("اضغط إضافة توكن في الأسفل").font(.caption).foregroundStyle(.secondary)
                        }.frame(maxWidth: .infinity).padding(.top, 8)
                    } else {
                        ForEach(store.entries(f.id)) { TokenCard(entry: $0).environmentObject(store) }
                    }
                }
            }
        }
    }

    private var bar: some View {
        HStack(spacing: 12) {
            Button { showInject = true } label: {
                Label("إضافة توكن", systemImage: "plus.circle.fill")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 15)
                    .background(Theme.accent).clipShape(RoundedRectangle(cornerRadius: 18))
            }.buttonStyle(Pressable()).disabled(store.selected == nil)
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
        .background(.black.opacity(0.55))
    }
}
