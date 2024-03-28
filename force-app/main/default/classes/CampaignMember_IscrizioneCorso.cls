/*
* Autore: Ramona/Alberto
* Data creazione: 17/06/2013
* Modifica:
* Descrizione:  La classe gestisce i ritorni delle iscrizioni autometiche ai corsi di formazione.
                E' legata al processo di invito automatico di una mail a un contatto nel momento
                in cui viene "invitato" a partecipare a un corso di formazione Bticino.
                
                L'utente può sia accettare e iscriversi che declinare l'invito.                
                
                ??? Se le iscrizioni sono chiuse cosa facciamo???
                
                
                
*/
  global class CampaignMember_IscrizioneCorso implements Messaging.InboundEmailHandler {

    global Messaging.InboundEmailResult handleInboundEmail (Messaging.inboundEmail email,Messaging.InboundEnvelope env)
    {
        // Create an inboundEmailResult object for returning the result of the Force.com Email Service
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        
        //metodo per la gestione delle regole di assegnazione delle code
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule= true;
        
        System.debug ('********* RAMONA: oggetto ---' + email.subject  + ' mail: ---'+ email.fromAddress  + ' test --' + email.plaintextBody );
         
        String IdCorso; 
        //recupero ID corso
        idCorso= email.plainTextBody.substring(email.plainTextBody.indexOf('<0>')+3, email.plainTextBody.indexOf('<stop>')).trim();
        System.debug ('********* RAMONA: oggetto ---' + idCorso );
        //recupero ID contatto tramite email
        Contact cont = [ select id from Contact
                        where email = :email.fromAddress                    
                    ];
        System.debug ('********* RAMONA: IdCorso' + IdCorso);
        System.debug ('********* RAMONA: cont ' + cont );
        
        //Aggiornamento stato Campaign member da Invitato a Iscvritto
        
        //Verifico se il contatto è presente nel campaignMember
        List <CampaignMember> lcm = [select id from CampaignMember
                                where ContactId = :cont.Id and CampaignId = :idCorso
                            ];
                            
        if (lcm.isempty())
        {
            //non esiste e lo inserisco
            System.debug ('********* RAMONA: sono in IF' + lcm );
            campaignMember cm = new CampaignMember();
            cm.campaignId = idCorso;
            cm.ContactId = cont.Id;
            cm.Status = 'Iscrizione';
            insert cm;
        }
        else
        { System.debug ('********* RAMONA: sono in else' + lcm );
            //esiste e aggiorno lo stato
            for( campaignMember c : lcm)
                { 
                    c.Status = 'Iscrizione';
                    update c;
                    System.debug ('********* RAMONA: c' + c );
                }
            
        }
        
       /* String Priorita;
        Case c = null;
        Case[] newCase = new Case[0];
        c = new Case(
            Priority = Priorita                   
        );

        if (c != null) {
            c.setOptions(dmo);
            insert c;
        } */
      
      
        // Set the result to true, no need to send an email back to the user with an error messag
        result.success = true;

        // Return the result for the Force.com Email Service
        return result;
    }
}