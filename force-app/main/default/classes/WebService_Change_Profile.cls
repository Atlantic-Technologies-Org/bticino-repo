global class WebService_Change_Profile {
    
    webservice static boolean run( Id id_profile ) {
        try {
            Id user_id = UserInfo.getUserId();
            User admin = [select Id from user where ProfileId = :Cost.PROFILE_ADMIN];
            system.runAs( admin ) {
                User u = new User(Id = user_id);
                u.ProfileId = id_profile;
                update u;
            }
            return true;
        } catch (Exception e) {
            return false;
        }
    }
}