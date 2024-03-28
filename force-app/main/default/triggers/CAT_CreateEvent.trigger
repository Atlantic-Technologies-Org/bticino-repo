//14/06/2016 - Rotatori - Modulo Intervento da Ticket - CRM 305

trigger CAT_CreateEvent on Case (before insert, before update) 
{
    Map<Id,Case> mapOld = 	Trigger.oldMap;
    
    for (Case c: Trigger.new)
    {
        if(c.Z_CAT_Intervento__c != null)
        {
            if(Trigger.isInsert || (Trigger.isUpdate && c.Z_CAT_Intervento__c != (mapOld.get(c.id).Z_CAT_Intervento__c)))
            {
                List<User> s = [select Id FROM User WHERE IsPortalEnabled = true AND IsActive = true AND Z_CAT_Titolare__c = true AND AccountId =: c.Z_CAT_Intervento__c];
                
                ///System.debug('*** Rotatori isInsert: '+Trigger.isInsert+' isUpdate: '+Trigger.isUpdate);
                //System.debug('*** Rotatori mapOld.get(c.id).Z_CAT_Intervento__c: '+mapOld.get(c.id).Z_CAT_Intervento__c);
                //System.debug('*** Rotatori Trigger c.Z_CAT_Intervento__c :'+c.Z_CAT_Intervento__c);
                //System.debug('*** Rotatori s.size '+s.size());
                
                if(s.size()!=0)
                    c.Z_Titolare_Intervento__c = s[0].Id;
                else
                    c.addError('Errore. Titolare CAT assente');
            }
        }
    }
}