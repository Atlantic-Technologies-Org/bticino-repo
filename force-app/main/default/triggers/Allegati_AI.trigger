trigger Allegati_AI on Attachment (after insert) {

    if(TriggerUtilities.isDisableForUser()){return;}

    Attachment  rigaAllegato ;
    
    if (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete) 
            {
                rigaAllegato= Trigger.New[0]; 

            } else if (Trigger.isDelete){

                rigaAllegato= Trigger.Old[0]; 

            }

    // Condizionamento ripresa dati
    //if ( TriggerUtilities.isDisableForUser() == false ){  
            List<Case> listAllegato = [select id, Z_Caso_Allegati__c from Case where id = :rigaAllegato.ParentId limit 1];
            if(!listAllegato.isEmpty()) {
            
                //INSERT e UNDELETE  
                if (Trigger.isInsert)
                {
                    //Alzo il flag Sollecito all'interno del tkt
                    listAllegato[0].Z_Caso_Allegati__c = true;
                }
    
                WFCAFGUtilities.stop = true;
                update listAllegato;
            }
    //}   
}