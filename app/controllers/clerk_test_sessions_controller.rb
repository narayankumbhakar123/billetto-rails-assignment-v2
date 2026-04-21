class ClerkTestSessionsController < ApplicationController
  def create
    session[:test_clerk_user_id] = params.require(:user_id)
    head :ok
  end

  def sign_in
    session[:test_clerk_user_id] = params.require(:user_id)
    redirect_to root_path
  end

  def destroy
    session.delete(:test_clerk_user_id)
    head :ok
  end
end
