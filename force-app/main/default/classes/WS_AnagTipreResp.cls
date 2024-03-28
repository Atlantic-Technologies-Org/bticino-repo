/*
*   Autore:         Roberto Dell'Acqua
*   Data creazione: 17/04/2014
*   Descrizione:    Classe richiamata da WS_AnagTipre per semplificare la gestione del codice
*                   
*/
global class WS_AnagTipreResp {
    
    XmlStreamWriter wrt;
    public boolean foundAnag;
    
    public WS_AnagTipreResp(XmlStreamWriter wrt){
        this.wrt = wrt;
        foundAnag = false;  
    }
      
    public WS_AnagTipre.Error Anagrafica_Tipre(String CodFtc){
    
        WS_AnagTipre.Error err;
        String IdFtc = null;
        system.debug('2 Codice FTC:' + codftc);
        
        // Recuper ID ftc da tabella User Se Ftc esiste 
        // é attivo e non dimissionario 
        List<User> ListFtc = [Select ID 
                                from User 
                               where Z_Cod_FTC_RM__c = :CodFtc
                                 and IsActive = true 
                                 and Z_Dimissionario__c = false];
                                       
        if (listFtc.isEmpty()) 
        {
            //FTC non ha clienti assegnati    
            system.debug('NESSUN FTC CON IL CODICE:' + Codftc);  
            err = new WS_AnagTipre.Error(5,'Nessun FTC con il codice: ' + CodFtc);
            writeEmptyAnag();
        }else
        {
            system.debug('FTC ESISTE:' + Codftc);  
            User UserFtc;
            userFtc = new User();
            UserFtc =  ListFtc.get(0);
            idFtc = UserFtc.Id;        
            system.debug('ID FTC :' + idFtc );
            
            if (idFtc != null && idFtc != '')
            {
                List<Account> listAcc = [Select id, Z_IDCliente__c, Name, BillingStreet,
                                             ADSF__HouseNumber__c, BillingCity,
                                             BillingPostalCode, BillingState,
                                             Z_Partita_IVA__c, Z_Codice_Fiscale__c,
                                             ( Select Phone, MobilePhone, Email, Salutation, 
                                                      FirstName, Lastname
                                                 from Contacts 
                                                where Z_Nominativo_Principale__c = true )
                                        from Account Ac
                                       where ownerid = :idFtc];
                                       
                if(listAcc.isEmpty())
                {   
                    //FTC non ha clienti assegnati    
                    err = new WS_AnagTipre.Error(6,'Nessun Cliente Assegnato');
                    writeEmptyAnag();
                }else
                {
                    foundAnag = true;
                    err = new WS_AnagTipre.Error(0,COST.WS_Valid_Code);   
                    wrt.writeStartElement(null, 'output', null);
                       
                    // FTC Ha clienti Assegnati
                    // Scorro la lista e scrivo 
                    For(Account acc: listAcc)
                    {
                       wrt.writeCharacters('\n\t\t\t');
                       wrt.writeStartElement(null, 'account', null);
                       wrt.writeCharacters('\n\t\t\t');
        
                        For(Contact con : acc.Contacts)
                        {
                            writeTipreAnag(acc.id, acc.Z_IDCliente__c, acc.Name, Acc.BillingStreet,
                                           acc.ADSF__HouseNumber__c, acc.BillingCity,acc.BillingPostalCode, 
                                           acc.BillingState, acc.Z_Partita_IVA__c, acc.Z_Codice_Fiscale__c,
                                           con.Lastname, con.FirstName, con.Salutation, con.Email,
                                           con.phone, con.MobilePhone);
                         }    
                         // wrt.writeCharacters('\t\t\t');              
                         wrt.writeEndElement(); //account
                     }                      
                
                    wrt.writeEndElement();  //output
                    
                    wrt.writeEndDocument(); 
                } 
            }
        }
       return err; 
    }

    void writeEmptyAnag(){
        
        wrt = new XmlStreamWriter();
        wrt.writeStartDocument(null, '1.0');
        wrt.writeProcessingInstruction('target', 'data');
        wrt.writeStartElement(null, 'output', null);
        wrt.writeEndElement();  //output    
        wrt.writeEndDocument();
        
    }
    
    //Genera l'xml di risposta a seconda del codice portale
    void writeTipreAnag (String idAcc, String Z_IDCliente, String AccName, String AccStreet,
                         String AccNumeroCivico, String AccCity, String AccPostalCode, 
                         String AccProvincia, String AccPiva, String AccCdf,
                         String ContCognome, String ContNome, String ContSalutation, 
                         String ContEmail, String Contphone, String ContMobilePhone){
  
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'anag', null);
        
        wrt.writeCharacters('\n\t\t\t\t');
            
        wrt.writeCharacters('\t');
        if(idAcc!=null && idAcc!=''){
            wrt.writeStartElement(null, 'ID_ACCOUNT', null);
            wrt.writeCharacters(idAcc);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'ID_ACCOUNT', null);
                             
        newLine();
                            
        if(Z_IDCliente!=null && Z_IDCliente!=''){
            wrt.writeStartElement(null, 'ID_CLIENTE_BIC', null);
            wrt.writeCharacters(Z_IDCliente);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'ID_CLIENTE_BIC', null);   
                             
        newLine();
        
        if(AccName!=null && AccName!=''){
            wrt.writeStartElement(null, 'RAG_SOCIALE', null);
            wrt.writeCharacters(AccName);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'RAG_SOCIALE', null);
        
        newLine();
                                
        if(AccStreet!=null && AccStreet!=''){
            wrt.writeStartElement(null, 'INDIRIZZO', null);
            wrt.writeCharacters(AccStreet);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'INDIRIZZO', null);
        
        newLine();
        
        if(AccNumeroCivico!=null && AccNumeroCivico!=''){
            wrt.writeStartElement(null, 'NUMERO_CIVICO', null);
            wrt.writeCharacters(AccNumeroCivico);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'NUMERO_CIVICO', null);
        
        newLine();
                   
        if(AccCity!=null && AccCity!=''){
            wrt.writeStartElement(null, 'CITTA', null);
            wrt.writeCharacters(AccCity);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'CITTA', null);
                             
        newLine();
           
        if(AccPostalCode!=null && AccPostalCode!=''){
            wrt.writeStartElement(null, 'CAP', null);
            wrt.writeCharacters(AccPostalCode);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'CAP', null);
                             
        newLine();
            
        if(AccProvincia!=null && AccProvincia!=''){
            wrt.writeStartElement(null, 'PROVINCIA', null);
            wrt.writeCharacters(AccProvincia);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'PROVINCIA', null);
                             
        newLine();
        
        if(AccPiva!=null && AccPiva!=''){
            wrt.writeStartElement(null, 'PIVA', null);
            wrt.writeCharacters(AccPiva);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'PIVA', null);
                             
        newLine();
        
        if(AccCdf!=null && AccCdf!=''){
            wrt.writeStartElement(null, 'CDF', null);
            wrt.writeCharacters(AccCdf);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'CDF', null);
                             
        newLine();
            
        if(ContCognome!=null && ContCognome!=''){
            wrt.writeStartElement(null, 'COGNOME', null);
            wrt.writeCharacters(ContCognome);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'COGNOME', null);
                             
        newLine();                      
                                
        if(ContNome!=null && ContNome!=''){
            wrt.writeStartElement(null, 'NOME', null);
            wrt.writeCharacters(ContNome);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'NOME', null);
                             
        newLine();
            
        if(ContSalutation!=null && ContSalutation!=''){
            wrt.writeStartElement(null, 'TITOLO', null);
            wrt.writeCharacters(ContSalutation);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'TITOLO', null);
        newLine();
            
        if(ContEmail!=null && ContEmail!=''){
            wrt.writeStartElement(null, 'EMAIL', null);
            wrt.writeCharacters(ContEmail);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'EMAIL', null);
        newLine();
        
        if(Contphone!=null && Contphone!=''){
            wrt.writeStartElement(null, 'TELEFONO', null);
            wrt.writeCharacters(Contphone);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'TELEFONO', null);
        
        newLine();
               
        if(ContMobilePhone!=null && ContMobilePhone!=''){
            wrt.writeStartElement(null, 'CELLULARE', null);
            wrt.writeCharacters(ContMobilePhone);
            wrt.writeEndElement();
        }else
            wrt.writeEmptyElement(null, 'CELLULARE', null);
        
        //newLine();
                             
        wrt.writeCharacters('\n\t\t\t\t');
        wrt.writeEndElement();  //Anag
        wrt.writeCharacters('\n\t\t\t');
                      
    }

    void newLine(){
        wrt.writeCharacters('\n\t\t\t\t\t');
    }
}