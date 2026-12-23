require 'rails_helper'

describe '/app/login', type: :request do
  context 'without DEFAULT_LOCALE' do
    # PATCH [crm-hide-sign-in]: the CRM gate replaces the sign-in page for plain GETs.
    it 'renders the CRM sign-in gate' do
      get '/app/login'
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Sign in via CRM')
    end
  end

  context 'with DEFAULT_LOCALE' do
    # PATCH [crm-hide-sign-in]: plain GETs to /app/login hit the CRM gate; ?admin=true
    # bypasses it, keeping DEFAULT_LOCALE coverage on the login page itself.
    it 'renders the dashboard' do
      with_modified_env DEFAULT_LOCALE: 'pt_BR' do
        get '/app/login?admin=true'
        expect(response).to have_http_status(:success)
        expect(response.body).to include "selectedLocale: 'pt_BR'"
      end
    end
  end

  context 'with non-HTML format' do
    # ensure_html_format runs ahead of the CRM gate, so JSON clients still get 406.
    it 'returns not acceptable for JSON with error message' do
      get '/app/login', headers: { 'Accept' => 'application/json' }
      expect(response).to have_http_status(:not_acceptable)
      expect(response.parsed_body).to eq({ 'error' => 'Please use API routes instead of dashboard routes for JSON requests' })
    end
  end

  # Routes are loaded once on app start
  # hence Rails.application.reload_routes! is used in this spec
  # ref : https://stackoverflow.com/a/63584877/939299
  context 'with CW_API_ONLY_SERVER true' do
    it 'returns 404' do
      with_modified_env CW_API_ONLY_SERVER: 'true' do
        Rails.application.reload_routes!
        get '/app/login'
        expect(response).to have_http_status(:not_found)
      end
      Rails.application.reload_routes!
    end
  end
end
