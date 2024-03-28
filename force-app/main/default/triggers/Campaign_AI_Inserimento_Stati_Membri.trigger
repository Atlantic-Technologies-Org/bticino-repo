/* Trigger che inserisce gli Stati dei Membri di un CORSO DI FORMAZIONE alla creazione di un nuovo Corso */
trigger Campaign_AI_Inserimento_Stati_Membri on Campaign (after insert) {

    Campaign c = Trigger.new[0];
    
    // Se si tratta di un CORSO DI FORMAZIONE o Tour Promozionale
    if((c.Type == cost.TIPO_CAMPAGNE || c.Type == cost.TIPO_CAMPAGNE_TP) && VariabiliStatiche.runInserimentoStatiMembri) {
        
        // Ricavo gli STATI dei Membri creati di default e li cancello dopo aver tolto il default
        List<CampaignMemberStatus> lCMS = [Select Id, Label, CampaignId, IsDefault, HasResponded
                                            From CampaignMemberStatus
                                            Where CampaignId = :c.Id];
        if(!lCMS.IsEmpty()) {
            
            List<CampaignMemberStatus> listCMSUpd = new List<CampaignMemberStatus>();
            
            for(CampaignMemberStatus cms : lCMS) {
                cms.IsDefault = false;
                listCMSUpd.add(cms);
            }
            
            update listCMSUpd;
            
            delete lCMS;
        }
    
        boolean isTest = Test.isRunningTest();
        //Evita problemi coi metodi di test perchè i sort order 1 e 2 sono riservati 
        integer offset = (!isTest? 0: 10);
    
        // Inserisco gli STATI dei Membri definiti per i Corsi
        List<CampaignMemberStatus> lcmsNew = new List<CampaignMemberStatus>();        
        CampaignMemberStatus cms1 = New CampaignMemberStatus();            
        cms1.SortOrder = 1 + offset;
        cms1.Label = 'Invitato';
        cms1.IsDefault = true;
        cms1.HasResponded = false;
        cms1.CampaignId = c.Id;
        
        CampaignMemberStatus cms2 = New CampaignMemberStatus();            
        cms2.SortOrder = 2 + offset;
        cms2.Label = 'Iscrizione';
        cms2.IsDefault = false;
        cms2.HasResponded = false;
        cms2.CampaignId = c.Id;
        
        CampaignMemberStatus cms3 = New CampaignMemberStatus();         
        cms3.SortOrder = 3 + offset;
        cms3.Label = 'Partecipazione';
        cms3.IsDefault = false;
        cms3.HasResponded = true;
        cms3.CampaignId = c.Id; 
            
        CampaignMemberStatus cms4 = New CampaignMemberStatus();            
        cms4.SortOrder = 4 + offset;
        cms4.Label = 'Disiscrizione';
        cms4.IsDefault = false;
        cms4.HasResponded = true;
        cms4.CampaignId = c.Id;
        
        CampaignMemberStatus cms5 = New CampaignMemberStatus();            
        cms5.SortOrder = 5 + offset;
        cms5.Label = 'Declinato';
        cms5.IsDefault = false;
        cms5.HasResponded = true;
        cms5.CampaignId = c.Id;  
              
        CampaignMemberStatus cms6 = New CampaignMemberStatus();            
        cms6.SortOrder = 6 + offset;
        cms6.Label = 'Waiting List';
        cms6.IsDefault = false;
        cms6.HasResponded = true;
        cms6.CampaignId = c.Id;  
              
        lcmsNew.add(cms1);
        lcmsNew.add(cms2);
        lcmsNew.add(cms3);        
        lcmsNew.add(cms4);        
        lcmsNew.add(cms5);                
        lcmsNew.add(cms6);
        try {                
            insert lcmsNew;            
        } catch (Exception qe) {                
            c.addError( 'ATTENZIONE: errore in inserimento STATI Membri - '+qe);            
        }
                
    }

}