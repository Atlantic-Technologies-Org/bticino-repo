/**
*   Autore:         Andrea Borsani
*   Data creazione: 29/10/2013
*   Descrizione:    Gestisce la conferma del cambio email per l'utente del portale
*
**/
public class IAM_EmailConfirmation {

    private Id      userId;
    public  String  email       {get; set;}
    public  Boolean isValid     {get; set;}
    public  Boolean isConfirmed {get; set;}
    private Boolean isLead;

    public IAM_EmailConfirmation(){
        
        try{
            
            isValid     = true;
            isConfirmed = false;
            isLead      = false;
            
            userId  = (Id) Apexpages.currentPage().getParameters().get('userid');
            email   = String.escapeSingleQuotes(EncodingUtil.urlDecode(Apexpages.currentPage().getParameters().get('email'),'UTF-8'));
            //System.debug('userid:'+userid);
            //System.debug('email:'+email);
            if (String.isBlank(userid)) {
                isValid = false;
                //System.debug('userid:'+userid);
                return;
            }
            
            if (String.isBlank(email)) {
                isValid = false;
                //System.debug('email:'+email);
                return;
            }
            
            
        }catch(Exception e){
            System.debug('ERRINIT:'+e.getMessage());
            isValid = false;
        }
    }
    
    public void emailConfirm(){
        System.debug('OOO');
        if(isValid){
            System.debug('BBBBB');
            //Verifica utente e mail temporanea
            Set<Id> setLeadId = new Set<Id>();
            Set<Id> setContactId = new Set<Id>();
           
            sObject sObj = userId.getSObjectType().newSObject();
            
            String query = 'Select Z_Login__c,Z_OldLogin__c,Z_isEnabled__c, Z_Lead__c, Z_Inattivo_x_decorrenza__c, Z_Contatto__c, Id '+
                            'From Z_PortalUser__c';
            
            String activeClause = ' and Z_isEnabled__c=true';
            
            if(sObj instanceof Lead){
                setLeadId.add(userId);
                query += ' where Z_Lead__c =:userId '+activeClause;
                isLead = true;
            }else
                if(sObj instanceof Contact){
                    setContactId.add(userId);
                    query += ' where Z_Contatto__c =:userId '+activeClause;
                }
            
            try{
            
                List<Z_PortalUser__c> listPU = Database.Query(query);
                
                if(!listPU.isEmpty()){  //L'utente esiste ed è attivo
                    
                    if(isLead){
                        
                        List<Lead> listLea = [select id,Z_EmailTmp__c,Email 
                                             from Lead 
                                             where id=:userId
                                             for update];
                                             
                        Lead tmpLead;
                        if(!listLea.isEmpty()){
                            
                            tmpLead = listLea[0];
                            if(tmpLead.Z_EmailTmp__c.equalsIgnoreCase(email)){
                                update new Lead(id=tmpLead.Id, Email =email, Z_EmailTmp__c=null);
                                isConfirmed = true; 
                            }
                        }
                        
                    }else{  //Contatto
                        
                        List<Contact> listCon = [select id,Z_EmailTmp__c,Email 
                                                 from Contact 
                                                 where id=:userId
                                                 for update];
                                             
                        Contact tmpCon;
                        if(!listCon.isEmpty()){
                            
                            tmpCon = listCon[0];
                            if(tmpCon.Z_EmailTmp__c==email){
                                update new Contact(id=tmpCon.Id, Email =email, Z_EmailTmp__c=null);
                                isConfirmed = true; 
                            }
                        }
                        
                    }
                    if (isConfirmed) {
	                	Z_PortalUser__c usercurrent = listPU.get(0);
		                usercurrent.Z_OldLogin__c = usercurrent.Z_Login__c;
		                usercurrent.Z_Login__c = email;
		                update usercurrent;
                    }
                } //if(!listPU.isEmpty())
                
                
            }catch(Exception e){
            	System.debug('ERRORE:'+e.getMessage());
                
            }
        }
        
        
    }
    
}