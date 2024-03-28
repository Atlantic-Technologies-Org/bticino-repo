/**
*   Autore:         Andrea Borsani
*   Data creazione: 14/04/2015
*   Descrizione:    Utilizzata per consentire all'utente di legare l'ODS all'impianto
*                   appartenente al cliente richiedente dell'ODS
*
**/
public class OrdineServAssociaImp {

    Id odsId;
    
    public List<CustImpianto> listCustImp   {get; set;}
    
    Z_OrdineServizio__c ods;
    
    String msgWarningNA = 'Operazione disponibile quando lo stato dell\'ODS è Registrato e'+
                          ' non è associato alcun impianto '; //--e il cliente richiedente NON è un GG, questa ultima regola è stata tolta da Margherita in data 24/7/2015--
    
    public OrdineServAssociaImp(ApexPages.StandardController stdCtrl){
        
        try{
            
            listCustImp = new List<custImpianto>();
            
            odsId = stdCtrl.getId();
        
            if(odsId!=null){
                
                //
                //modificata da Margherita su richiesta di Geranzani Monica
                //ods = [select id, Z_Cliente__c, Stato__c, Z_Impianto__c, Z_Cliente__r.Z_Macrocategoria__c
                //        from Z_OrdineServizio__c
                //        where id=:odsId];
                //
                ods = [select id, Z_Cliente__c, Stato__c, Z_Impianto__c
                        from Z_OrdineServizio__c
                        where id=:odsId];
                
                system.debug('$$$ ods '+ods);//+' - ods.Z_Cliente__r.Z_Macrocategoria__c '+ods.Z_Cliente__r.Z_Macrocategoria__c);
                //if
                //(ods.Stato__c=='Registrato' && ods.Z_Impianto__c==null && ods.Z_Cliente__r.Z_Macrocategoria__c!=Cost.MACROCAT_GG){
                //
                
                if(ods.Stato__c==Cost.ODS_REGISTRATO && ods.Z_Impianto__c==null){
                
                    //*** Estrazione impianti per il cliente ***
                    String queryFS = 'select id,Name ';
                    Set<String> setFieldsName = new Set<String>();
                    for(Schema.FieldSetMember fsMemb: SObjectType.Asset.FieldSets.BindAssetODS.getFields())
                        setFieldsName.add(fsMemb.getFieldPath());
                    
                    for(String currfieldName: setFieldsName)
                        queryFS+=', '+currfieldName;
                    
                    String idCliente = ods.Z_Cliente__c;
                    queryFS +=' from Asset '+
                              ' where Z_Cliente_Finale__c= :idCliente';
                    
                    for(Asset imp: Database.query(queryFS))
                        listCustImp.add(new CustImpianto(imp));
                    
                    if(listCustImp.isEmpty())
                        systemMessage.messageWarning('Nessun impianto disponibile per il cliente richiedente');
                    
                }else
                    systemMessage.messageWarning(msgWarningNA);
            }
            
        }catch(Exception e){
            
            SystemMessage.messageError(''+e);
        }
    }
    
    //Effettua l'associazione fra ODS-Impianto
    public void AssociaImpianto(){
        
        try{
            
            integer tot=0;
            custImpianto selImp;
            
            //*** Verifica numero impianti selezionati ***
            for(custImpianto custImp: listCustImp)
                if(custImp.selected){
                    
                    selImp = custImp;
                    tot++;
                }
            
            if(tot==0 || tot>1)
                SystemMessage.messageWarning('Selezionare un solo impianto');
            else{
                
                //Verifico lo stato dell'ods
                //Z_OrdineServizio__c tmpOds = [select id, Stato__c, Z_Impianto__c, Z_Cliente__r.Z_Macrocategoria__c
                //                             from Z_OrdineServizio__c
                //                             where id=:odsId
                //                             for update];
                //                         
                //if(tmpOds.Stato__c=='Registrato' && tmpOds.Z_Impianto__c==null && tmpOds.Z_Cliente__r.Z_Macrocategoria__c!=Cost.MACROCAT_GG){
                //
                Z_OrdineServizio__c tmpOds = [select id, Stato__c, Z_Impianto__c 
                                             from Z_OrdineServizio__c
                                             where id=:odsId
                                             for update];
                                   
                if(tmpOds.Stato__c==Cost.ODS_REGISTRATO && tmpOds.Z_Impianto__c==null ){
    
                    //*** Associazione ODS - Impianto ***
                    update new Z_OrdineServizio__c(Id= odsId, Z_Impianto__c = selImp.Imp.Id);
                    SystemMessage.messageConfirm('Associazione impianto avvenuta con successo');
                }else
                    systemMessage.messageWarning(msgWarningNA);
            }
            
        }catch(Exception e){
            
            SystemMessage.messageError(''+e);
        }
    }
    
    public class custImpianto{
        
        public boolean  selected    {get; set;}
        public Asset    imp         {get; set;}
        
        public custImpianto(Asset imp){
            
            selected = false;
            this.imp = imp;
        }
    }
}