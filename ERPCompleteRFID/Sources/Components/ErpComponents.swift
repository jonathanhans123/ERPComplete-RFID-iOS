import SwiftUI

struct ErpGradientHeader: View {
    let title: String
    let subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title2.bold())
                .foregroundStyle(.white)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            LinearGradient(colors: [AppColors.indigoPrimary, AppColors.indigoDark], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct ErpCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.slateSurface)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
    }
}

struct ErpPrimaryButton: View {
    let title: String
    var loading = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Spacer()
                if loading { ProgressView().tint(.white) }
                Text(loading ? "Please wait…" : title).fontWeight(.semibold)
                Spacer()
            }
            .padding(.vertical, 14)
            .background(AppColors.indigoPrimary)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(loading)
    }
}

struct ErpScaffold<Content: View>: View {
    let title: String
    var subtitle: String? = nil
    var onBack: (() -> Void)? = nil
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            if onBack != nil {
                HStack {
                    Button(action: { onBack?() }) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(title).font(.title2.bold())
                    if let subtitle {
                        Text(subtitle).font(.subheadline).foregroundStyle(AppColors.slateMuted)
                    }
                    content
                }
                .padding(16)
            }
        }
        .background(AppColors.slateBackground)
    }
}

struct WorkflowTile: View {
    let tile: WorkflowTileModel
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: tile.icon)
                    .font(.title2)
                    .foregroundStyle(AppColors.indigoPrimary)
                    .frame(width: 44, height: 44)
                    .background(AppColors.indigoPrimary.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 4) {
                    Text(tile.title).font(.headline).foregroundStyle(AppColors.slateOnSurface)
                    Text(tile.subtitle).font(.caption).foregroundStyle(AppColors.slateMuted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(AppColors.slateMuted)
            }
            .padding(14)
            .background(AppColors.slateSurface)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

struct ReaderStatusCard: View {
    @EnvironmentObject private var reader: RfidReaderService

    var body: some View {
        ErpCard {
            HStack {
                Circle().fill(reader.isConnected ? AppColors.successGreen : .orange).frame(width: 10, height: 10)
                Text(reader.statusMessage).font(.subheadline)
                Spacer()
            }
        }
    }
}
