import SwiftUI

public struct TrafficRingCard: View {
    public let subscription: Subscription?
    
    public init(subscription: Subscription?) {
        self.subscription = subscription
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(subscription?.name ?? "No Subscription Active")
                        .font(.system(size: 16, weight: .bold))
                        .lineLimit(1)
                    
                    Text(subscription?.formattedExpire ?? "Import a subscription to start")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Citrus icon / badge
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 12))
                        .foregroundColor(IyokanTheme.primaryOrange)
                    Text("Citrus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(IyokanTheme.primaryOrange)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(IyokanTheme.primaryOrange.opacity(0.12))
                .cornerRadius(12)
            }
            
            if let sub = subscription, sub.totalBytes > 0 {
                // Progress Bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.gray.opacity(0.18))
                            .frame(height: 10)
                        
                        Capsule()
                            .fill(IyokanTheme.citrusGradient)
                            .frame(width: max(10, geo.size.width * CGFloat(sub.usagePercentage)), height: 10)
                    }
                }
                .frame(height: 10)
                
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Used Data")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        Text(sub.formattedUsed)
                            .font(.system(size: 15, weight: .semibold))
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .center, spacing: 2) {
                        Text("Remaining")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        Text(sub.formattedRemaining)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(IyokanTheme.primaryOrange)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Total Plan")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        Text(sub.formattedTotal)
                            .font(.system(size: 15, weight: .semibold))
                    }
                }
            } else {
                HStack {
                    Text("Unlimited Traffic")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(IyokanTheme.successGreen)
                    Spacer()
                }
            }
        }
        .padding(16)
        .iyokanCard()
    }
}
