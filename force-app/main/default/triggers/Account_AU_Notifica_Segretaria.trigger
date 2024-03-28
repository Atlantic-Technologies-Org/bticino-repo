trigger Account_AU_Notifica_Segretaria on Account (after update) {

//////////////////////////////////////////////////////////////////////////////////////////
// Nel caso di modifica di alcuni campi sensisibili (es. indirizzo) su un account 
// Fatturabile viene inviata una mail alla segretaria di region di competenza
//////////////////////////////////////////////////////////////////////////////////////////

    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;

 if (!TriggerUtilities.isDisableForUser())
    {        
        Account new_acc = Trigger.new[0]; Account old_acc = Trigger.old[0];
        
        //User curruser = [select Email,UserRole.Name from User where Id = :UserInfo.getUserId()][0];
        
        //Cliente Fatturabile e modifica eseguita da un FTC          
        if (!old_acc.Z_Stato_Fatt__c )
        {
            String[] fields = new List<String>();
            //EScudo: aggiungere Z_MacroArea__c?
            if (new_acc.Z_Canale_Territori__c != old_acc.Z_Canale_Territori__c)
                fields.add('Area di competenza');
            if (new_acc.Name != old_acc.Name)
                fields.add('Ragione Sociale');
            if (new_acc.Z_Partita_IVA__c != old_acc.Z_Partita_IVA__c)
                fields.add('Partita IVA');
            if (new_acc.Z_Codice_Fiscale__c != old_acc.Z_Codice_Fiscale__c)
                fields.add('Codice Fiscale');
            if (new_acc.BillingStreet != old_acc.BillingStreet)
                fields.add('Via');
            if (new_acc.BillingCity != old_acc.BillingCity)
                fields.add('Città');
            if (new_acc.BillingPostalCode != old_acc.BillingPostalCode )
                fields.add('CAP');
            if (new_acc.BillingState != old_acc.BillingState)
                fields.add('Provincia');
            if (new_acc.BillingCountry != old_acc.BillingCountry)
                fields.add('Nazione');

            system.debug('fields :' + fields);
    
            if (fields.size() != 0)
            {
                List<String> address = new List<String>();
                String Region='';
                String area ='';
                List<User> touser=new List<User>();
                
                if ( old_acc.BillingCountry == 'IT' ) 
                {
                    //11/06/18, EScudo modifico logica con nuova gerarchia di vendita
                    //Verifico che la region sia un numero
                    /*
                    boolean isNumber=true;
                    try{
                        Decimal.valueOf(old_acc.Z_Region__c);
                    }catch(Exception e){
                        isNumber=false;
                    }
                                
                    //Determino l'area di competenza
                    if(old_acc.Z_Canale_Territori__c==Cost.CANALE_TERRITORI_DCI)
                    {
                        //Estrazione di tutti gli utenti con Ruolo "SEG-" nella region del cliente
                        Region=Cost.RUOLO_SEG + '-R' + StringUtilities.Pad(old_acc.Z_Region__c,'0',2,true);
                        system.debug('&&& Region: ' + Region);
                        touser=[select Email from User where isActive=true and UserRole.Name=:Region];
                    }
                    else if(old_acc.Z_Canale_Territori__c==Cost.CANALE_TERRITORI_DIY)
                    {   //Estrazione di tutti gli utenti con Ruolo "DIY"
                        Region=Cost.RUOLO_DIY;
                        touser=[select Email from User where isActive=true and UserRole.Name=:Region];
                    }
                    else if(old_acc.Z_Canale_Territori__c==Cost.CANALE_TERRITORI_KAP)
                    {                       
                        if(isNumber)
                        {   
                            //La region del cliente è un numero
                            //Recupero l'elenco delle segretarie associate alla region del cliente
                            Region=Cost.RUOLO_SEG + '-R' + StringUtilities.Pad(old_acc.Z_Region__c,'0',2,true);
                            touser=[select Email from User where isActive=true and UserRole.Name=:Region];
                        }
                    
                        //Recupero l'elenco delle segretarie KAP
                        List<User> seg_kap_users=[select Email from User where isActive=true and UserRole.Name=:(Cost.RUOLO_SEG+'-'+Cost.RUOLO_KAP)];
                        touser.addAll(seg_kap_users);       
                    }
                    */
                    if(String.isNotBlank(old_acc.Z_MacroArea__c) && AccountUtilities.isMacroArea(old_acc.Z_MacroArea__c) ){
                        area=Cost.RUOLO_SEG+'-'+ old_acc.Z_MacroArea__c;
                    }
                    else
                        area = Cost.RUOLO_DIY;
                    system.debug('&&& area: ' + area);
                    touser=[select Email from User where isActive=true and UserRole.Name=:area];
                } else{    
                    system.debug('Cliente ESTERO ******** :' + old_acc.BillingCountry);
                    // Estero
                    touser=[select Email from User where isActive=true and UserRole.Name=:Cost.RUOLO_GDPE];
                }
                
                for (User u:touser)
                    address.add (u.Email);

               system.debug('&&&address :' + address);  
                
                //Se ho recuperato dei destinatari invio la mail   
                if(address.size()>0)
                {
                    String fieldHtmlList = '<ul style="position:relative; top:2em">';
            
                    for (String field : fields)
                        fieldHtmlList += '<li>' + field;
        
                    fieldHtmlList += '</ul>';
    
                    String data = DateUtilities.convertToEUFormat(Date.today(),'-');
    
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        
                    mail.setToAddresses(address);
                    mail.setSenderDisplayName(UserInfo.getName());
    
                    mail.setSubject('Il cliente ' + new_acc.Name + ' è stato modificato il giorno ' + data);
                    mail.setHtmlBody('<p style="font-family: Verdana">Il cliente ' + new_acc.Name + ' (codice ' + new_acc.Z_IDCLiente__c + ') è stato modificato il giorno ' + data + '.<br>I campi modificati sono i seguenti:  <br>' + fieldHtmlList + '<span style="font-family:Verdana; position:relative; top:2em"><a href="https://tapp0.salesforce.com/' + new_acc.Id + '">Clicca qui per accedere al cliente modificato</a></span>');
        system.debug('mail :' + mail);
                    mail.setUseSignature(false);
        
                    Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
                } //if(address.size()>0)
            } //if (fields.size() != 0)
        } //if (!old_acc.Z_Stato_Fatt__c )

    }
}