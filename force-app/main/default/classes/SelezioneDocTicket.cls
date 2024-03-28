/********************************
    Creata da: Ramona e Roberto
    Data: 18 febbraio 2010
********************************/

public class SelezioneDocTicket
{   

    private String                  idTicket;
    private String                  idOwner;
    private String                  IdDoc;
    private decimal                 QtaDoc;
    private string                  giacenza;
    public Case                     ticket{get; set;}
    public List<Z_DocTecnica__c>    docTrovati{get; set;} 
    public String                   docInfo{get; set;}
    public List<CustomDocument>     customDoc{get; set;}
   

    public SelezioneDocTicket()
    {
        try
        {   
            //customDoc = New List<CustomDocument>(); 
            idTicket = ApexPages.currentPage().getParameters().get('idCase');
            idOwner  = ApexPages.currentPage().getParameters().get('OwnerId');
            
            if(ticket==null)
                ticket = [Select Id
                            From Case
                           Where Id=:idTicket ] ;
        }catch(Exception e)
        {
            SystemMessage.controllerError('docTicket', e);
        }
    }
  
/*************************************
Metodo     : FindDoc
Descrizione: se si imposta un valore di ricerca nel campo Nome/Codice Documento
             ritorna l'elenco dei codici che corrispondono a tale valore
*************************************/
    public PageReference findDoc()
    {
        try
        {
            if(docInfo!=null && docInfo!='')
            {
                List<List<SObject>> searchList = [FIND :docInfo IN ALL FIELDS RETURNING Z_DocTecnica__c ( Name, id)];
                List<Z_DocTecnica__c>  docFind = (List<Z_DocTecnica__c>)searchList[0];
                
                docTrovati = new List<Z_DocTecnica__c>();
                for(List<Z_DocTecnica__c> currList: [Select Z_DocTecnica_Seleziona__c,
                                                            Name,
                                                            Z_DocTecnica_Descrizione__c                    
                                                     from   Z_DocTecnica__c
                                                     where  Id IN :docFind
                                                       and  Z_DocTecnica_Disattivo__c = false 
                                                   Order by Z_DocTecnica_Descrizione__c limit 900])
                {
                    docTrovati.addAll(currList);
                }
            }else
            {
                docTrovati = new List<Z_DocTecnica__c>();
                for(List<Z_DocTecnica__c> currList: [Select Z_DocTecnica_Seleziona__c,
                                                            Name,
                                                            Z_DocTecnica_Descrizione__c                    
                                                     from   Z_DocTecnica__c
                                                     where  Z_DocTecnica_Disattivo__c = false 
                                                   Order by Z_DocTecnica_Descrizione__c limit 900])
                {
                    docTrovati.addAll(currList);
                }
            }
            
            //A.Franzini 28.04.2011: Gestione visualizzazione in rosso dei documenti tecnici già associati al tkt
            customDoc = New List<CustomDocument>();
            if (!docTrovati.isEmpty()) {
                for(Z_DocTecnica__c doc: docTrovati) {
                    CheckDocSelezionato(doc); 
                }
            }
            
            return null;
        }catch(Exception e)
        {
            return SystemMessage.controllerError('selezioneDocTicket', e);
        }
    }
 
/*************************************
Metodo     : Save
Descrizione: Riporta i documenti selezionati nell'elenco correlato dei movimenti di magazzino
             e nell'elenco correlato dei documenti assegnati al ticket.
*************************************/
  public PageReference save()
    {
        try
        {
            if(docTrovati!=null)
            {
                /*
                    Preparo le righe dei movimenti di magazzino
                */
                //List<Z_Movimenti_Documentazione__c> newMovDoc = new List<Z_Movimenti_Documentazione__c>();
                List<Z_DocTecnica__c>               newDocTec = new List<Z_DocTecnica__c>();
                
                /* Ramona - 01/12/2015 - commentato perchè non più gestito
                for(Z_DocTecnica__c curr:docTrovati)
                {
                    if(curr.Z_DocTecnica_Seleziona__c)
                    {
                        Z_Movimenti_Documentazione__c riga_mov = new Z_Movimenti_Documentazione__c();
                        riga_mov.Z_MovDocumentazione_NumTicket__c = idTicket;
                        riga_mov.Z_MovDocumentazione_Titolare__c = idOwner ;
                        riga_mov.Z_MovDocumentazione_Quantita__c = 1;
                        riga_mov.Z_MovDocumentazione_CodDoc__c = curr.Id; 
                        riga_mov.Z_MovDocumentazione_Causale__c = Cost.CauMovImpegnato;
                        system.debug ('%%%%%%%%%%%%%%riga_mov.Z_MovDocumentazione_Causale__c -->'+ riga_mov.Z_MovDocumentazione_Causale__c); 
                        
                        newMovDoc.add(riga_mov);
                                         
                        
                        //UpdateQtaDoc(riga_mov.Z_MovDocumentazione_CodDoc__c,riga_mov.Z_MovDocumentazione_Quantita__c);
                                                
                        
                        Z_DocTecnica__c rigaDocTec = new Z_DocTecnica__c();
                        rigaDocTec = [ Select ID,
                                              Name,
                                              Z_DocTecnica_Impegnato__c,
                                              Z_DocTecnica_Giacenza__c
                                         from Z_DocTecnica__c
                                        where Name = :curr.Name
                                        limit 1];
                        
                        rigaDocTec.Z_DocTecnica_Impegnato__c = rigaDocTec.Z_DocTecnica_Impegnato__c + 1;
                        rigaDocTec.Z_DocTecnica_Giacenza__c  = rigaDocTec.Z_DocTecnica_Giacenza__c - 1;
                        newDocTec.add(rigaDocTec );
                        
                        
                        //ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.FATAL, 'Dopo Select :'+ newDocTec[0].Z_DocTecnica_Giacenza__c);
                        //ApexPages.addMessage(m);
                        //return null;
                        
                    }
                }
                */
                /*
                    Preparo le righe dei Documenti Allegati al ticket
                */
                Boolean isFirst = true;
                String DocName ;
                
                List<Z_Documentazione_Tecnica_Tkt__c> newDocTkt = new List<Z_Documentazione_Tecnica_Tkt__c>();
                for(Z_DocTecnica__c curr: docTrovati)
                {
                    if(curr.Z_DocTecnica_Seleziona__c)
                    {
                        Z_Documentazione_Tecnica_Tkt__c riga_doc_tkt = new Z_Documentazione_Tecnica_Tkt__c();
                        riga_doc_tkt.Z_Caso_DocTecTkt__c = idTicket;
                        riga_doc_tkt.Z_DocTecnicaTkt_Descrizione__c = curr.Z_DocTecnica_Descrizione__c;
                        riga_doc_tkt.Z_DocTecnicaTkt_Quantita__c = 1;
                        riga_doc_tkt.Z_DocTecnicaTkt_CodDoc__c = curr.Id; // codice Documento
                        newDocTkt.add(riga_doc_tkt);                    
                        
                        if ( !isFirst )
                           DocName += ',' + curr.Name;
                        else {
                           isFirst = false;
                           DocName = curr.Name;
                         }      
                     }
                }
                Case Caso = [Select id, Z_Gestione_Doc__c from Case where id = :idTicket for update];
                if (Caso.Z_Gestione_Doc__c == null ) 
                     Caso.Z_Gestione_Doc__c = DocName;
                else
                    Caso.Z_Gestione_Doc__c += ',' + DocName;
                
                update Caso;
                
                /*
                    Salvataggio Movimenti Magazzino e Doc Ticket
                */
                /* Ramona - 01/12/2015 - commentato perchè non più gestito
                if(newMovDoc==null || newMovDoc.size()==0 || newDocTkt==null || newDocTkt.size()==0 )
                */
                if(newDocTkt==null || newDocTkt.size()==0 )
                {
                    ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun Documento è stato selezionato.');
                    ApexPages.addMessage(m);
                    return null;
                }else
                {
                    //Database.SaveResult[] resultMov = Database.Insert(newMovDoc,false);
                    Database.SaveResult[] resultDtk = Database.Insert(newDocTkt,false);
                    Database.SaveResult[] resultDtec = Database.Update(newDocTec,false);
                    PageReference page = new PageReference('/'+idTicket);
                    page.setRedirect(true);
                                        
                    /* Ramona - 01/12/2015 - commentato perchè non più gestito
                    for(Database.SaveResult sr:resultMov)
                        if(!sr.isSuccess())
                        {
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, sr.getErrors().get(0).getMessage());
                            ApexPages.addMessage(m);
                            page = null;
                        }
                    */    
                    for(Database.SaveResult sr:resultDtk )
                        if(!sr.isSuccess())
                        {
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, sr.getErrors().get(0).getMessage());
                            ApexPages.addMessage(m);
                            page = null;
                        }   
                         
                    for(Database.SaveResult sr:resultDtec )
                        if(!sr.isSuccess())
                        {
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, sr.getErrors().get(0).getMessage());
                            ApexPages.addMessage(m);
                            page = null;
                        }        
                    return page;
                }
                
            }else
            {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Nessun documento è stato selezionato.');
                ApexPages.addMessage(m);
                return null;
            }
        }catch(Exception e)
        {
            return SystemMessage.controllerError('selezioneDocumenti', e);
        }  
    }

//************************************ NON USATO
//Metodo     : UpdateQtaDoc
//Descrizione: Aggiorna le quantità impegnato e giacenza del documento
//*************************************/
/* public PageReference UpdateQtaDoc(string IdDoc, decimal QtaDoc)
    {
        try
        { 
          ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.INFO, 'UpdateQtaDoc');
          Z_DocTecnica__c docTec = new Z_DocTecnica__c();
          docTec  = [ Select Z_DocTecnica_Impegnato__c,
                             Z_DocTecnica_Giacenza__c
                      from Z_DocTecnica__c
                      where  Id = :IdDoc
                      limit 1
                    ];
                    
                               
            docTec.Z_DocTecnica_Impegnato__c = docTec.Z_DocTecnica_Impegnato__c + 1;    
            docTec.Z_DocTecnica_Giacenza__c = docTec.Z_DocTecnica_Giacenza__c - 1;
            
            Database.SaveResult result = Database.Update(docTec,false);
           
            return null;
        }catch(Exception e)
        {
            return SystemMessage.controllerError('selezioneDocumenti', e);
        }   
    }
*/
    // NON USATO
    public PageReference saveOther()
    {
        return null;
    }

    

    public PageReference cancel()

    {
        PageReference page = new PageReference('/'+idTicket);
        page.setRedirect(true);
        return page;
    }   

    //A.Franzini 28.04.2011: Gestione visualizzazione in rosso dei documenti tecnici già associati al tkt
    public void CheckDocSelezionato(Z_DocTecnica__c doc) {
        // Ricavo se i documenti sono già stati selezionati per il tkt
        List<Z_Documentazione_Tecnica_Tkt__c> listDocTkt = [Select Id, Name, Z_Caso_DocTecTkt__c, Z_DocTecnicaTkt_CodDoc__c from Z_Documentazione_Tecnica_Tkt__c         
                                                            where Z_Caso_DocTecTkt__c = :ticket.Id and Z_DocTecnicaTkt_CodDoc__c = :doc.Id];                                                     
        if(!listDocTkt.isEmpty())
            customDoc.add(New CustomDocument(doc,true));
        else
            customDoc.add(New CustomDocument(doc,false));
    }

    //A.Franzini 28.04.2011: Gestione visualizzazione in rosso dei documenti tecnici già associati al tkt
    public class CustomDocument {                    
        public Z_DocTecnica__c    document{get; set;}                
        public Boolean            selezionato{get; set;}                                          
        public CustomDocument (Z_DocTecnica__c doc,Boolean sel) {                                
            document = doc;                        
            selezionato = sel;             
        }        
    }
    
    }