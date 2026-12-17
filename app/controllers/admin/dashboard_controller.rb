class Admin::DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!

  def index
    @eth_balance = wallet_balance
    @pending_bounties = Bounty.where(paid: false).includes(:user, :conjecture)
    @escrowed_bounties = Bounty.where(paid: true, released_at: nil).includes(:user, :conjecture)
  end

  private

  # The dashboard should still open when no wallet is set up or the Ethereum node doesn't answer.
  def wallet_balance
    EthereumWallet.balance
  rescue => e
    Rails.logger.warn("[AdminDashboard] Wallet balance unavailable: #{e.message}")
    nil
  end

  def require_admin!
    unless current_user&.admin?
      redirect_to root_path, alert: "You are not authorized to access this page."
    end
  end
end
