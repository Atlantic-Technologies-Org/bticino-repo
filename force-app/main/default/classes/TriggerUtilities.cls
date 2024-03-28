/**
 * Author:          -
 * Created date:    -
 * Description:     Utility class for trigger, that contains static variables
 * Test classes:    TEST_TriggerUtilities
 */
public class TriggerUtilities {

  public static Boolean isBicUser() {
    return UserInfo.getUserName().startsWith('bic-');
  }

  private static boolean disable = null; 
  public static Boolean isDisableForUser() {

    if (disable == null)
        disable = [select   Z_Disattiva_Trigger__c
                    from    User
                    where   Id = :UserInfo.getUserId()].Z_Disattiva_Trigger__c;
	return disable;
  }

    //05/02/2016:ABorsani: usato per ignorare il bypass trigger
    public static boolean isBypassTrigger{
        get{
            if(isBypassTrigger==null){
                boolean value   = UserPermission__c.getInstance()?.Z_BypassDisattivaTrigger__c;
                isBypassTrigger = value==null? false : value;
            }
            return isBypassTrigger;
        }
        set;
    }
    //

    private static boolean disableZed = null;

    public static Boolean isDisableOggettoZed() {
        if (disableZed == null)
            disableZed = [select    DisabilitaControlloZED__c
                            from    User
                            where   Id = :UserInfo.getUserId()].DisabilitaControlloZED__c;
        return disableZed;
    }
}