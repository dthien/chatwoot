FactoryBot.define do
  factory :conversation_participant do
    conversation
    account

    # after(:build) instead of before(:build): factory_bot >= 6.7 runs before(:build)
    # callbacks with a nil instance (on 6.4.x they never ran). after(:build) fires on
    # both versions and receives the built participant.
    after(:build) do |participant|
      if participant.user.blank?
        participant.user = create(:user, account: participant.account)
        create(:inbox_member, user: participant.user, inbox: participant.conversation.inbox)
      end
    end
  end
end
