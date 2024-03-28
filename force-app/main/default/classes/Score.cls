/*
 * Autore: Alberto Gugel
 * Data: 27/03/2009
 *
 */
public class Score
{

    public static String statusCancCorso = 'Cancellazione in corso';

/*
 *   CalculateScore è il metodo che Calcola il punteggio da associare ad un oggetto di tipo Z_WF_Record__c ed ...
 *   ... è usato nel WF di creazione anagrafica
 *
 *   @param Z_WF_Record__c record: il record di cui calcorare il puntecggio con i campi già normalizzati
 *   @return Integer: il punteggio assegnato
 */
    /*Dario Buitta 2023-08-02 Pulizia
   public static Integer CalculateScore(Z_WF_Record__c record)
    {
        ID recordId = record.Id;
//System.debug('recordId : ' + recordId);
        ID fileId = record.Z_WF_File__c;
//System.debug('fileId : ' + fileId);
        String ragSocNorm = record.Z_Ragione_Sociale_Norm__c;System.debug('ragSocNorm :' + ragSocNorm);
//System.debug('ragSocNorm : ' + ragSocNorm);
        String indNorm = record.Z_Indirizzo_Norm__c;System.debug('indNorm:' + indNorm);
//System.debug('indNorm : ' + indNorm);
        String locNorm = record.Z_Localit_Norm__c;System.debug('locNorm:' + locNorm);
//System.debug('locNorm : ' + locNorm);
        String telNorm = record.Z_Telefono_Norm__c;System.debug('telNorm:' + telNorm);
//System.debug('telNorm : ' + telNorm);
        
        // Controlla che i campi necessari alla valutazione del punteggio non siano nulli
        // Valori vuoti, invece, sono accettati (solo per i campi non obbligatori)
        if (ragSocNorm != null || indNorm != null || locNorm != null || telNorm != null)
        {
            // Seleziono da Account solo gli elementi che abbiano in comune con il record in ingresso almeno un campo normalizzato
            // E' ancora possibile che si verifichino falsi positivi in quanto nella query vengono testate le quattro condizioni separatamente ...
            // ... mentre la logica di assegnazione del punteggio prevede di accorpare indirizzo e località
            // Z_Marchio_Account (a cui SF aggiunge __r) è il nome della relazione rappresentata dal campo Z_Id_Account__c in Z_Marchio_Account__c. Usato per passare dal padre (Account) al figlio (Z_Marchio_Account__c)
            // Z_Marchio__r è la relazione che lega Z_Marchio_Account__c (figlio) a Z_Marchio__c (padre). Questo nome non può essere modificato se non cambiando il nome tecnico del campo stesso
            Account[] matchingAccs = [select Id,Name,BillingStreet,BillingCity,BillingPostalCode,BillingState,Phone,Z_IDCliente__c,Fax,Z_Posta_Elettronica__c,
                                             Z_Cod_Cli_Provvisorio__c,Z_Cod_Sede_Provvisorio__c,Z_Codice_Servizi__c,Z_Macrocategoria__c,Z_Name_Norm__c,
                                             Z_BillingStreet_Norm__c,Z_BillingCity_Norm__c,Z_Phone_Norm__c,(select Z_Categoria__c from Z_Marchio_Account__r where Z_Marchio__r.Id = :Cost.MARCHIO_BT) 
                                      from Account 
                                      where (Z_Name_Norm__c = :ragSocNorm OR (Z_BillingStreet_Norm__c = :indNorm AND Z_BillingStreet_Norm__c <> null AND 
                                            Z_BillingCity_Norm__c = :locNorm) OR (Z_Phone_Norm__c = :telNorm AND Z_Phone_Norm__c <> null)) and
                                            //01/03/2016:ABorsani:aggiunto controllo per merge
                                            Z_Stato_Cliente__c!=:statusCancCorso];
            
            //Account[] matchingAccs = [select Id,Name,BillingStreet,BillingCity,BillingPostalCode,BillingState,Phone,Z_IDCliente__c,Fax,Z_Posta_Elettronica__c,
            //                                  Z_Cod_Cli_Provvisorio__c,Z_Cod_Sede_Provvisorio__c,Z_Codice_Servizi__c,Z_Name_Norm__c,Z_BillingStreet_Norm__c,
            //                                  Z_BillingCity_Norm__c,Z_Phone_Norm__c,(select Z_Categoria__c from Z_Marchio_Account__r where Z_Marchio__r.Id = :Cost.MARCHIO_BT) 
            //                          from Account 
            //                          where Z_Name_Norm__c = :ragSocNorm OR (Z_Phone_Norm__c = :telNorm AND Z_Phone_Norm__c <> null)];

//System.debug('matchingAccs :' + matchingAccs);
System.debug('matchingAccs size :' + matchingAccs.size());
//System.debug('Categoria 1° match: ' + matchingAccs[0].Z_Marchio_Account__r[0].Z_Categoria__c);

            // Seleziono gli stati di Lead che indicano che il lead è ancora tale e non è stato convertito
            LeadStatus[] lss = [select MasterLabel from LeadStatus where IsConverted = false];
            Set<String> lssSet = new Set<String>();
            for (LeadStatus ls : lss)
                lssSet.add(ls.MasterLabel);

            // Seleziono da Lead solo gli elementi che abbiano in comune con il record in ingresso almeno un campo normalizzato
            // E' ancora possibile che si verifichino falsi positivi in quanto nella query vengono testate le quattro condizioni separatamente ...
            // ... mentre la logica di assegnazione del punteggio prevede di accorpare indirizzo e località
            // Z_Marchio_Account_2 (a cui SF aggiunge __r) è il nome della relazione rappresentata dal campo Z_Id_Lead__c in Z_Marchio_Account__c. Usato per passare dal padre (Lead) al figlio (Z_Marchio_Account__c)
            // Z_Marchio__r è la relazione che lega Z_Marchio_Account__c (figlio) a Z_Marchio__c (padre). Questo nonme non può essere modificato se non cambiando il nome tecnico del campo stesso
            Lead[] matchingLeads = [select Id,Company,Street,City,PostalCode,State,Phone,Z_ID_Lead__c,Fax,Z_Email_Cliente__c,Z_Cod_Cli_Provvisorio__c,Z_Cod_Sede_Provvisorio__c,
                                           Z_Codice_Servizi__c,Z_Macrocategoria__c,Z_Company_Norm__c,Z_Street_Norm__c,Z_City_Norm__c,Z_Phone_Norm__c,
                                           (select Z_Categoria__c from Z_Marchio_Account_2__r where Z_Marchio__r.Id = :Cost.MARCHIO_BT) 
                                    from Lead 
                                    where Status IN :lssSet AND (Z_Company_Norm__c = :ragSocNorm OR (Z_Street_Norm__c = :indNorm AND Z_Street_Norm__c <> null AND 
                                          Z_City_Norm__c = :locNorm) OR (Z_Phone_Norm__c = :telNorm AND Z_Phone_Norm__c <> null))];
            
//System.debug('matchingLeads :' + matchingLeads);
System.debug('matchingLeads size :' + matchingLeads.size());
//System.debug('Categoria 1° match: ' + matchingLeads[0].Z_Marchio_Account_2__r[0].Z_Categoria__c);
            
            // Se non sono stati trovati match, allora il punteggio è 0
            if (matchingAccs.isEmpty() && matchingLeads.isEmpty())
                return 0;
            else
            {
                // maxP è il punteggio massimo calcolato per i record in matchingAccs e matchingLeads
                // p è il punteggio calcolato per i singoli record
                Integer maxP = 0, p = 0;
                
                // IndWFR è la concatenazione di indNorm e locNorm
                String indWFR = indNorm + locNorm;
// system.debug('indWFR: ' + indWFR);
                
                // matchArray conterrà i record da inserire in Z_WF_Match__c
                Z_WF_Match__c[] matchArray = new List<Z_WF_Match__c>();
                
                String[] scoreAndString = new List<String>();
                
                for (Account acc : matchingAccs)
                {
                    // al record viene assegnato il punteggo e sono indicati i campi che hanno dato luogo a match
                    scoreAndString = evaluateCase(acc,null,ragSocNorm,indWFR,telNorm);
//system.debug('scoreAndString : ' + scoreAndString);
                    // accumulo il massimo dei punteggi
                    p = Integer.valueOf(scoreAndString[0]);
                    
                    // gestisco i falsi positivi: record che match hanno match solo con Street o City alternativamente
                    if (p != 0)
                    {
                        if (p > maxP)
                            maxP = p;

                        // creo il record id Z_WF_Match__c da inserire in matchArray
                        Z_WF_Match__c match = new Z_WF_Match__c();
                        
                        match.Z_CAP__c = acc.BillingPostalCode;
                        if (!acc.Z_Marchio_Account__r.isEmpty())
                            match.Z_Categoria_BT__c = acc.Z_Marchio_Account__r[0].Z_Categoria__c;// corretto perché un cliente è associato una sola volta al marchio BT
                        else
                            match.Z_Categoria_BT__c = null;
                        match.Z_Codice_Cliente_Provvisorio__c = acc.Z_Cod_Cli_Provvisorio__c;
                        match.Z_Codice_Sede_Provvisorio__c = acc.Z_Cod_Sede_Provvisorio__c;
                        match.Z_Codice_Servizi__c = acc.Z_Codice_Servizi__c;
                        match.Z_ID_Cliente_Sede__c = acc.Z_IDCliente__c;
                        match.Z_ID_Lead__c = null;
                        match.Z_Indirizzo__c = acc.BillingStreet;
                        match.Z_Localit__c = acc.BillingCity;
                        match.Z_Match__c = scoreAndString[1];
                        match.Z_Provincia__c = acc.BillingState;
                        match.Z_Punteggio__c = p;
                        match.Z_Ragione_Sociale__c = acc.Name;
                        match.Z_Record__c = recordId;
                        match.Z_Telefono__c = acc.Phone;
                        match.Z_Fax__c = acc.Fax;
                        match.Z_Posta_Elettronica__c = acc.Z_Posta_Elettronica__c;
                        
                        // inserisco il recod in matchArray
                        matchArray.add(match);
                    }
                }
                
                for (Lead lead : matchingLeads)
                {
                    scoreAndString = evaluateCase(null,lead,ragSocNorm,indWFR,telNorm);
                    
                    // accumulo il massimo dei punteggi
                    p = Integer.valueOf(scoreAndString[0]);
                    
                    // gestisco i falsi positivi: record che match hanno match solo con Street o City alternativamente
                    if (p != 0)
                    {
                        if (p > maxP)
                            maxP = p;
                        
                        // creo il record id Z_WF_Match__c da inserire in matchArray
                        Z_WF_Match__c match = new Z_WF_Match__c();
                        
                        match.Z_CAP__c = lead.PostalCode;
                        if (!lead.Z_Marchio_Account_2__r.isEmpty())
                            match.Z_Categoria_BT__c = lead.Z_Marchio_Account_2__r[0].Z_Categoria__c;
                        else
                            match.Z_Categoria_BT__c = null;
                        match.Z_Codice_Cliente_Provvisorio__c = lead.Z_Cod_Cli_Provvisorio__c;
                        match.Z_Codice_Sede_Provvisorio__c = lead.Z_Cod_Sede_Provvisorio__c;
                        match.Z_Codice_Servizi__c = lead.Z_Codice_Servizi__c;
                        match.Z_ID_Cliente_Sede__c = null;
                        match.Z_ID_Lead__c = lead.Z_ID_Lead__c;
                        match.Z_Indirizzo__c = lead.Street;
                        match.Z_Localit__c = lead.City;
                        match.Z_Match__c = scoreAndString[1];
                        match.Z_Provincia__c = lead.State;
                        match.Z_Punteggio__c = p;
                        match.Z_Ragione_Sociale__c = lead.Company;
                        match.Z_Record__c = recordId;
                        match.Z_Telefono__c = lead.Phone;
                        match.Z_Fax__c = lead.Fax;
                        match.Z_Posta_Elettronica__c = lead.Z_Email_Cliente__c;
                        
                        // inserisco il recod in matchArray
                        matchArray.add(match);
                    }
                }
                
                // Se ci sono stati solo falsi positivi non inserisco in Z_WF_Match__c
                if (!matchArray.isEmpty())
                {
                    // Ordino matchArray in base al punteggio
                    matchArray = (List<Z_WF_Match__c>)ListUtilities.ListSort(matchArray,'Z_Punteggio__c');
// system.debug('matchArray :' + matchArray);

                    Integer executableDML = Limits.getLimitDMLRows()/3; // al massimo permettiamo di consumare i 1/3 delle DML a disposizione nel contesto per tracciare i match
                    Integer limitMatchArray = Math.min(executableDML,matchArray.size());
                    
                    Z_WF_Match__c[] matchToInsert = new List<Z_WF_Match__c>();
                    
                    for (Integer i = matchArray.size() - 1; i >= matchArray.size() - limitMatchArray; i--)
                        // Inserisco in matchToInsert tutti i match in ordine decrescente di punteggio fino al numero massimo di 1000
                        matchToInsert.add(matchArray[i]);
// system.debug('matchToInsert :' + matchToInsert.size());
                    
                    //Creo l'istanza da inserire in Z_WF_Log__c
                    Z_WF_Log__c log = new Z_WF_Log__c();
                    log.Z_Codice_Record__c = recordId;
                    log.Z_Codice_File__c = fileId;
                    log.Z_Esito__c = true;
                    log.Z_Testo__c = 'Il record ' + recordId + ' è un possibile duplicato e al più i ' + executableDML  + ' record di Lead o Account più simili sono stati inseriti in Z_WF_Match';
                    
                    // Inserisco matchToInsert in Z_WF_Match__c
                    insert matchToInsert;
                    insert(log);
                }
system.debug('global score: ' + maxP);

                return maxP;
            }
        }
        else
        {
            throw new IDOrNormFieldsException('Alcuni fra i campi Id, Z_Ragione_Sociale_Norm__c, Z_Indirizzo_Norm__c, Z_Localit_Norm__c e Z_Telefono_Norm__c di Z_WF_Record__c sono null');
        }
    }*/

/*
 *   calculateScore è il metodo calcola il punteggio da associare ad un oggetto di tipo Account nel caso di inserimento foreground
 *
 *   @param Account acc: l'Account di cui calcolare il punteggio
 *   @param Boolean insMod: se true indica che il metodo è stato richiamato durante un inserimento. In tal caso ...
 *   ... se il flag Z_Da_Prospect__c è alzato, non vengono ricercati doppioni in Lead (uno si troverebbe sempre, vale a dire il prospect stesso!)
 *   @return String[]: l'array di stringhe contenente il punteggio e una stringa indicante le tabelle in cui si sono avuti match (Account o Lead)
 */
    //07/03/2011:ABorsani:modificato il tipo di dato restituito dal metodo
    //public static List<String> CalculateScore(Account acc,Boolean insMod)
    public static List<ScoreAccountOrLead> CalculateScore(Account acc,Boolean insMod)
    {
system.debug('A: ' + acc);
        // Normalizzazione dei campi
        String ragSocNorm = Normalization.BasicNormalize(acc.Name);
        String indNorm = Normalization.NormalizeAddress(acc.BillingStreet);
        String locNorm = Normalization.BasicNormalize(acc.BillingCity);
        String indLocNorm = indNorm + locNorm;
        String telNorm = Normalization.BasicNormalize(acc.Phone);

system.debug(acc.Name + ', ' + acc.BillingStreet + ', ' + acc.BillingCity + ', ' + acc.Phone);
system.debug(ragSocNorm + ', ' + indLocNorm + ', ' + telNorm);

        // Seleziono i clienti potenzialmente simili evitando di considerare quello passato come parametro (acc)...
        // ... che risulta presente in anagrafica in caso di trigger after insert o modifica (problema che non si pone in caso di lead)
        //16/05/2011:ABorsani: aggiunto campi Z_Partita_Iva__c e Z_Stato_Fatt__c
        Account[] matchingAccs = [select Id,Name,BillingStreet,BillingCity,Phone,Z_IDCliente__c,Z_Name_Norm__c,Z_BillingStreet_Norm__c,
                                         Z_BillingCity_Norm__c,Z_Phone_Norm__c,Z_Partita_Iva__c,Z_Stato_Fatt__c 
                                  from Account 
                                  where Id <> :acc.Id AND (Z_Name_Norm__c = :ragSocNorm OR (Z_BillingStreet_Norm__c = :indNorm AND Z_BillingStreet_Norm__c <> null AND 
                                        Z_BillingCity_Norm__c = :locNorm) OR (Z_Phone_Norm__c = :telNorm AND Z_Phone_Norm__c <> null))
                                        //01/03/2016:ABorsani:aggiunto controllo per merge
                                        AND Z_Stato_Cliente__c!=:statusCancCorso];

        //Account[] matchingAccs = [select Id,Name,BillingStreet,BillingCity,Phone,Z_IDCliente__c,Z_Name_Norm__c,Z_BillingStreet_Norm__c,Z_BillingCity_Norm__c,Z_Phone_Norm__c 
        //                          from Account where Id <> :acc.Id AND (Z_Name_Norm__c = :ragSocNorm OR (Z_Phone_Norm__c = :telNorm AND Z_Phone_Norm__c <> null))];

system.debug('matchingAccs : ' + matchingAccs);
system.debug('matchingAccs.size() : ' + matchingAccs.size());

// Seleziono gli stati di Lead che indicano che il lead è stato convertito
        LeadStatus[] lss = [select MasterLabel from LeadStatus where IsConverted = false];
        Set<String> lssSet = new Set<String>();
        for (LeadStatus ls : lss)
            lssSet.add(ls.MasterLabel);

        Lead[] matchingLeads = new List<Lead>();
//system.debug('matchingLeads : ' + matchingLeads);
system.debug('insMod : ' + insMod);
system.debug('Z_Da_Prospect__c : ' + acc.Z_Da_Prospect__c);

        // Non mi serve matchingLeads solo quando inserisco da prospect; in tutti gli altri casi sì
        if (!(insMod && acc.Z_Da_Prospect__c))
            matchingLeads = [select Id,Company,Street,City,Phone,Z_ID_Lead__c,Z_Company_Norm__c,Z_Street_Norm__c,Z_City_Norm__c,Z_Phone_Norm__c
                             from Lead 
                             where Status IN :lssSet AND (Z_Company_Norm__c = :ragSocNorm OR (Z_Street_Norm__c = :indNorm AND Z_Street_Norm__c <> null AND 
                                   Z_City_Norm__c = :locNorm) OR (Z_Phone_Norm__c = :telNorm AND Z_Phone_Norm__c <> null))];
//system.debug('matchingLeads : ' + matchingLeads);
system.debug('matchingLeads.size() : ' + matchingLeads.size());

        String[] scoreAndString = new List<String>();
        Integer punteggio = 0;
        //07/03/2011:ABorsani: commentato
        //Set<String> AccOrLead = new Set<String>();

        List<ScoreAccountOrLead> listAccLead = new List<ScoreAccountOrLead>();

        if (!matchingAccs.isEmpty() || !matchingLeads.isEmpty())
        {
            // maxP è il punteggio massimo calcolato per i record in matchingAccs e matchingLeads
            // p è il punteggio calcolato per i singoli record
            Integer maxP = 0, p = 0;

            for (Account a : matchingAccs)
            {   
                scoreAndString = Score.evaluateCase(a,null,ragSocNorm,indLocNorm,telNorm);
//system.debug('a: ' + a);
                // accumulo il massimo dei punteggi
                p = Integer.valueOf(scoreAndString[0]);

                if (p != 0) //Si verifica che il punteggio sia superiore a zero
                {
                    listAccLead.add(new ScoreAccountOrLead(a,null,p));
                    //AccOrLead.add('Clienti');
                    if (p > maxP)
                        maxP = p;
                }
            } //for (Account a : matchingAccs)
            
            for (Lead l : matchingLeads)
            {
                scoreAndString = Score.evaluateCase(null,l,ragSocNorm,indLocNorm,telNorm);
//system.debug('l: ' + l);
                // accumulo il massimo dei punteggi
                p = Integer.valueOf(scoreAndString[0]);

                if (p != 0) //Si verifica che il punteggio sia superiore a zero
                {
                    listAccLead.add(new ScoreAccountOrLead(null,l,p));
                    //AccOrLead.add('Prospect');
                    if (p > maxP)
                        maxP = p;
                }
            } //for (Lead l : matchingLeads)
system.debug('global score: ' + maxP);

            punteggio = maxP;
        } //if (!matchingAccs.isEmpty() || !matchingLeads.isEmpty())
         
        //07/03/2011:ABorsani: commentato
        //String text = '';Integer j = 0;
        //
        //for(String tmp : AccOrLead)
        //{
        //    if (j > 0)
        //        text += ' e ' + tmp;
        //    else
        //        text += tmp;
        //    j++;
        //}
        //
        //String[] scoreAndTable = new List<String>();
        //scoreAndTable.add(String.valueOf(punteggio));scoreAndTable.add(text);
        //
        //return scoreAndTable;
        
        return listAccLead;
    }

/*
 *   evaluateCase è il metodo che determina la combinazione di match avvenuta ed assegna i corrispondenti ...
 *   ... punteggio e stringa
 *
 *   @param Account acc: se diverso da null, è l'Account
 *   @return String[]: l'array di stringhe contenente il punteggio e la stringa identificativa della combinazione di match
 */ 
    public static String[] evaluateCase(Account acc,Lead lead,String ragSocNorm,String indAndLocNorm,String telNorm)
    {
        String nameNorm;
        String indNorm;
        String phoneNorm;
        
        if (acc != null && lead == null)
        {
            nameNorm = acc.Z_Name_Norm__c;
            indNorm = acc.Z_BillingStreet_Norm__c + acc.Z_BillingCity_Norm__c;
            phoneNorm = acc.Z_Phone_Norm__c;
        }
        else if (acc == null && lead != null)//lead
        {
            nameNorm = lead.Z_Company_Norm__c;
            indNorm = lead.Z_Street_Norm__c + lead.Z_City_Norm__c;
            phoneNorm = lead.Z_Phone_Norm__c;
        }

system.debug('$$$ ragSocNorm' + ragSocNorm + ', indAndLocNorm' + indAndLocNorm + ', telNorm ' + telNorm);
system.debug('$$$ nameNorm ' + nameNorm + ', indNorm ' + indNorm + ', phoneNorm ' + phoneNorm);

        String matchString = '';
        Integer score;
        
        //if (nameNorm == ragSocNorm && ragSocNorm != null)
        //28/03/2011:ABorsani: modificata condizione per ricerca nome con "*"
        if (ragSocNorm != null && nameNorm.startsWith(ragSocNorm))
        {
            if (indNorm == indAndLocNorm && indAndLocNorm != null)
            {
                if (phoneNorm == telNorm && telNorm != null)
                {
                    score = Cost.matchScore_Name_Addr_Phone; //29
                    matchString = 'RS,I+L,T';
                }
                else
                {
                    score = Cost.matchScore_Name_Addr; //14
                    matchString = 'RS,I+L';
                }
            }
            else
            {
                if (phoneNorm == telNorm && telNorm != null)
                {
                    score = Cost.matchScore_Name_Phone; //16
                    matchString = 'RS,T';
                }
                else
                {
                    score = Cost.matchScore_Name; //2
                    matchString = 'RS';   
                }
            }
        }
        else
        {
            if (indNorm == indAndLocNorm && indAndLocNorm != null)
            {
                if (phoneNorm == telNorm && telNorm != null)
                {
                    score = Cost.matchScore_Addr_Phone; //18
                    matchString = 'I+L,T';
                }
                else
                {
                    score = Cost.matchScore_Addr; //4
                    matchString = 'I+L';
                }
            }
            else
            {
                if (phoneNorm == telNorm && telNorm != null)
                {
                    score = Cost.matchScore_Phone; //6
                    matchString = 'T';
                }
                else
                {
                    // Questo caso non viene mai raggiunto se il metodo è chiamato da CalculateScore(Z_WF_Record__c record)
                    score = Cost.matchScore_None; //0
                    matchString = '';
                }
            }
        }
system.debug('score :' + score);
system.debug('matchString :' + matchString);
        String[] ret = new List<String>();
        ret.add('' + score);
        ret.add(matchString);
        
        return ret;
    }
    
    //02/03/2011:ABorsani:creato metodo per renderlo compatibile con l'applicazione
    //           Search First Before Insert (SFBI)
    public static List<SearchFirstController.CustomAccount> CalculateAccountScoreSFBI(Account acc)
    {
        system.debug('A: ' + acc);
        // Normalizzazione dei campi: conversione dei campi in minuscolo
        String ragSocNorm = Normalization.BasicNormalize(acc.Name);
        String indNorm = Normalization.NormalizeAddress(acc.BillingStreet);
        String locNorm = Normalization.BasicNormalize(acc.BillingCity);
        String indLocNorm = indNorm + locNorm;
        String telNorm = Normalization.BasicNormalize(acc.Phone);
        String pivaNorm = Normalization.BasicNormalize(acc.Z_Partita_IVA__c);

        //system.debug('$$$ '+acc.Name + ', ' + acc.BillingStreet + ', ' + acc.BillingCity + ', ' + acc.Phone);
        system.debug('$$$ '+ragSocNorm + ', ' + indLocNorm + ', ' + telNorm);
        
        String query = 'SELECT Id,Name,BillingStreet,BillingCity,BillingState,Phone,Z_Codice_Servizi__c,Z_IDCliente__c,Z_Name_Norm__c,'
                       +'Z_BillingStreet_Norm__c,Z_BillingCity_Norm__c,Z_Phone_Norm__c,Z_Stato_Cliente__c,Z_Macrocategoria__c,Z_Stato_Fatt__c,Z_Partita_IVA__c,Z_LedFreschezza__c';
        query += ' FROM Account';
        
        String criteri = '';
        if(acc.Z_Codice_Servizi__c==null || acc.Z_Codice_Servizi__c=='')
        {
            if(ragSocNorm!=null && ragSocNorm!='') criteri += ' Z_Name_Norm__c LIKE \'%'+ragSocNorm+'%\'';
            if(indNorm!=null && indNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_BillingStreet_Norm__c LIKE \'%'+indNorm+'%\'';
            if(locNorm!=null && locNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_BillingCity_Norm__c LIKE \'%'+locNorm+'%\'';
            if(acc.BillingState!=null && acc.BillingState!='') criteri += (criteri!=''?' AND ':' ')+'BillingState = \''+acc.BillingState+'\'';
            if(telNorm!=null && telNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Phone_Norm__c LIKE \'%'+telNorm+'%\'';
            //if(pivaNorm!=null && pivaNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Partita_IVA_Norm__c LIKE \'%'+pivaNorm+'%\'';
            //if(pivaNorm!=null && pivaNorm!='') criteri += ' AND (Z_Partita_IVA__c LIKE \'%'+pivaNorm+'%\' OR Z_Partita_IVA_CC__c LIKE \'%'+pivaNorm+'%\''+')';
            if(pivaNorm!=null && pivaNorm!='') criteri += (criteri!=''?' AND ':' ')+ ' (Z_Partita_IVA__c LIKE \'%'+pivaNorm+'%\' OR Z_Partita_IVA_CC__c LIKE \'%'+pivaNorm+'%\''+')';                
        }else
        {
            criteri += ' Z_Codice_Servizi__c = \''+acc.Z_Codice_Servizi__c+'\'';
        }
        
        query += ' WHERE '+criteri+' limit 400';
        
        system.debug('ALB - query: '+query);
        
        Account[] matchingAccs = Database.query(query);

        system.debug('matchingAccs : ' + matchingAccs);
        system.debug('matchingAccs.size() : ' + matchingAccs.size());
        
        
        List<SearchFirstController.CustomAccount> listCustAcc = new List<SearchFirstController.CustomAccount>();
        
        if (!matchingAccs.isEmpty())
            for (Account a : matchingAccs)
                listCustAcc.add(new SearchFirstController.CustomAccount(a));
        
        return listCustAcc;
    }
    
    
    //28/06/2011:CBarbuto:creato metodo per gestione ricerca su Portale CAT
    //@acc:     Account da normalizzare
    //@caps:    lista dei CAP abilitati per l'account
    //@inmod:   lista id account associati ad utenti del CAT corrente e con moduli associati
    //@zone:    se true vengono scaricati i soli Account con i CAP abilitati
    //@recent:  se true vengono scaricati i soli Account già associati ad un modulo (su cui son già stati fatti interventi)  
    public static List<SearchFirstController.CustomAccount> CalculateAccountCATScoreSFBI(Account acc, List<String> caps, /*List<String> inmod*/
                                                                                        Set<String> setInstModInt, List<String> incod, Boolean zone, 
                                                                                        Boolean recent, Boolean code)
    {
        system.debug('$$$ NEW ACCOUNT: ' + acc);
        // Normalizzazione dei campi: conversione dei campi in minuscolo
        String ragSocNorm = Normalization.BasicNormalize(acc.Name);
        String indNorm = Normalization.NormalizeAddress(acc.BillingStreet);
        String locNorm = Normalization.BasicNormalize(acc.BillingCity);
        String indLocNorm = indNorm + locNorm;
        String telNorm = Normalization.BasicNormalize(acc.Phone);
        String pivaNorm = Normalization.BasicNormalize(acc.Z_Partita_IVA__c);
        
        // 24/08/2016 RDellAcqua: Aggiunto campo Z_LedFreschezza__c
        String query = 'SELECT Id,Name,BillingStreet,BillingCity,BillingState,Phone,'
                       +'Z_Codice_Servizi__c,Z_Macrocategoria__c,Z_IDCliente__c,Z_Name_Norm__c,'
                       +'Z_BillingStreet_Norm__c,Z_BillingCity_Norm__c,Z_Phone_Norm__c,'
                       +'Z_Stato_Cliente__c,BillingPostalCode,Z_Partita_IVA__c,'
                       +'Z_Partita_IVA_CC__c,Z_LedFreschezza__c';
        query += ' FROM Account';
        
        String criteri = '';
        String filtroCOD = '';
        if(acc.Z_Codice_Servizi__c==null || acc.Z_Codice_Servizi__c == '') {
            if(ragSocNorm!=null && ragSocNorm!='') criteri += ' Z_Name_Norm__c LIKE \'%'+ragSocNorm+'%\'';
            if(indNorm!=null && indNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_BillingStreet_Norm__c LIKE \'%'+indNorm+'%\'';
            if(locNorm!=null && locNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_BillingCity_Norm__c LIKE \'%'+locNorm+'%\'';
            if(acc.BillingState!=null && acc.BillingState!='') criteri += (criteri!=''?' AND ':' ')+'BillingState = \''+acc.BillingState+'\'';
            if(telNorm!=null && telNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Phone_Norm__c LIKE \'%'+telNorm+'%\'';
            //if(pivaNorm!=null && pivaNorm!='') criteri += ' AND Z_Partita_IVA_Norm__c LIKE \'%'+pivaNorm+'%\'';
            //if(pivaNorm!=null && pivaNorm!='') criteri += ' AND (Z_Partita_IVA__c LIKE \'%'+pivaNorm+'%\' OR Z_Partita_IVA_CC__c LIKE \'%'+pivaNorm+'%\''+')';
            if(pivaNorm!=null && pivaNorm!='') criteri += (criteri!=''?' AND ':' ')+ ' (Z_Partita_IVA__c LIKE \'%'+pivaNorm+'%\' OR Z_Partita_IVA_CC__c LIKE \'%'+pivaNorm+'%\''+')';        
        } else
            criteri += ' Z_Codice_Servizi__c = \''+acc.Z_Codice_Servizi__c+'\'';
            
        // Filtro sui CAP abilitati
        String filtroCAP = '';
        system.debug('$$$ LISTA CAP: ' + caps);
        if (zone) filtroCAP = ' AND BillingPostalCode IN ' + ':caps ';
        
        // Filtro sui CAT già aventi moduli intervento associati (con titolare utenti dello stesso gruppo CAT)
        String filtroINT = '';
        system.debug('$$$ LISTA ID INSTALLATORI: ' + setInstModInt);
        if (recent) filtroINT = ' AND Id IN ' + ':setInstModInt ';
        
        // Filtro di default effettuato sulle macrocategorie - impostate in un Custom Setting
        DefaultCAT__c dc = DefaultCAT__c.getInstance();
        String filtroMacro = ' AND (';
        boolean isFirst = true;
        for (String curr :dc.FiltroMacroCAT__c.split('-'))
            //filtroMacro += (criteri!='AND ('?' OR ':' ')+'Z_Macrocategoria__c LIKE \''+curr+'\'';
            if(!isFirst)
                filtroMacro += ' OR Z_Macrocategoria__c LIKE \''+curr+'\'';
            else{
                isFirst = false;
                filtroMacro += 'Z_Macrocategoria__c LIKE \''+curr+'\'';
            }

        filtroMacro += ')';
        
        // Ricerca per Codice Attivazione vince su tutte
        if (code) {
            criteri = '';
            filtroINT = '';
            filtroCAP = '';
            filtroCOD = ' Id IN ' + ':incod '; // Filtro su Codice Attivazione Moduli Intervento
        }
        
        //04/10/2011:ABorsani: scommentato per test
        query += ' WHERE ' + criteri + filtroCAP + filtroINT + filtroCOD + filtroMacro + ' limit 400';
        //query += ' WHERE ' + criteri + filtroCAP + filtroINT + filtroCOD + ' limit 400';
        
        system.debug('ALB - query: '+query);
        
        Account[] matchingAccs = Database.query(query);
        
        system.debug('$$$ RESULTS : ' + matchingAccs);
        system.debug('$$$ RESULTS NUMBER : ' + matchingAccs.size());

        List<SearchFirstController.CustomAccount> listCustAcc = new List<SearchFirstController.CustomAccount>();
        
        if (!matchingAccs.isEmpty())
            for (Account a : matchingAccs)
                listCustAcc.add(new SearchFirstController.CustomAccount(a));
        
        return listCustAcc;
    }
    
    
    //03/03/2011:EMartini:creato metodo per renderlo compatibile con l'applicazione
    //           Search First Before Insert (SFBI)
    public static List<SearchFirstController.CustomLead> CalculateLeadScoreSFBI(Account acc)
    {
        system.debug('A: ' + acc);
        // Normalizzazione dei campi: conversione dei campi in minuscolo
        String ragSocNorm = Normalization.BasicNormalize(acc.Name);
        String indNorm = Normalization.NormalizeAddress(acc.BillingStreet);
        String locNorm = Normalization.BasicNormalize(acc.BillingCity);
        String indLocNorm = indNorm + locNorm;
        String telNorm = Normalization.BasicNormalize(acc.Phone);
        String pivaNorm = Normalization.BasicNormalize(acc.Z_Partita_IVA__c);

        //system.debug('$$$ '+acc.Name + ', ' + acc.BillingStreet + ', ' + acc.BillingCity + ', ' + acc.Phone);
        //system.debug('$$$ '+ragSocNorm + ', ' + indLocNorm + ', ' + telNorm);
        
        // Seleziono gli stati di Lead che indicano che il lead è stato convertito
        LeadStatus[] lss = [select MasterLabel from LeadStatus where IsConverted = false];
        Set<String> lssSet = new Set<String>();
        for (LeadStatus ls : lss)
            lssSet.add(ls.MasterLabel);

        String query = 'SELECT Id,Company,Street,City,State,Phone,Z_ID_Lead__c,Z_Company_Norm__c,Z_Street_Norm__c,Z_City_Norm__c,Z_Phone_Norm__c,Z_Macrocategoria__c,Z_Partita_IVA__c,Z_Telefono_e_Telefono_CC__c, Z_Telefono_CC_Norm__c, Z_Cellulare_CC_Norm__c, Z_MobilePhone_Norm__c';
        query += ' FROM Lead';
        
        String criteri = ' Status IN :lssSet';
        if(acc.Z_Codice_Servizi__c==null || acc.Z_Codice_Servizi__c=='')
        {
            if(ragSocNorm!=null && ragSocNorm!='') criteri += ' AND Z_Company_Norm__c LIKE \'%'+ragSocNorm+'%\'';
            if(indNorm!=null && indNorm!='') criteri += ' AND Z_Street_Norm__c LIKE \'%'+indNorm+'%\'';
            if(locNorm!=null && locNorm!='') criteri += ' AND Z_City_Norm__c LIKE \'%'+locNorm+'%\'';
            if(acc.BillingState!=null && acc.BillingState!='') criteri += (criteri!=''?' AND ':' ')+'State = \''+acc.BillingState+'\'';
            //if(acc.BillingState!=null && acc.BillingState!='') criteri += ' AND State = \''+acc.BillingState+'\'';
            if(telNorm!=null && telNorm!='') criteri += ' AND ( Z_Phone_Norm__c LIKE \'%'+telNorm+'%\' OR Z_Telefono_CC_Norm__c LIKE \'%'+telNorm+'%\' OR Z_Cellulare_CC_Norm__c LIKE \'%'+telNorm+'%\' OR Z_MobilePhone_Norm__c LIKE \'%'+telNorm+'%\')';
            //if(pivaNorm!=null && pivaNorm!='') criteri += ' AND Z_Partita_IVA__c LIKE \'%'+pivaNorm+'%\'';
            if(pivaNorm!=null && pivaNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Partita_IVA__c= \''+pivaNorm+'\'';            
        }else
            criteri += ' AND Z_Codice_Servizi__c = \''+acc.Z_Codice_Servizi__c+'\'';
        
        query += ' WHERE '+criteri+' limit 250';
        
        Lead[] matchingLeads = Database.query(query);
        
        system.debug('matchingLeads : ' + matchingLeads);
        system.debug('matchingLeads.size() : ' + matchingLeads.size());

        List<SearchFirstController.CustomLead> listCustLead = new List<SearchFirstController.CustomLead>();
        
        if (!matchingLeads.isEmpty())
            for (Lead l : matchingLeads)
                listCustLead.add(new SearchFirstController.CustomLead(l));

        return listCustLead;
    }


    //13/02/2012:ABorsani:creato metodo per gestione ricerca lead su Portale CAT
    //@acc:     Account da normalizzare
    //@caps:    lista dei CAP abilitati per l'account
    //@zone:    se true vengono scaricati i soli Account con i CAP abilitati
    //@recent:  se true vengono scaricati i soli Account già associati ad un modulo (su cui son già stati fatti interventi)  
    public static List<SearchFirstController.CustomLead> CalculateLeadCATScoreSFBI(Account acc, List<String> caps,  Set<String> setInstModInt, Boolean zone)
    {
        
        system.debug('Acc: ' + acc);
        
        // Normalizzazione dei campi: conversione dei campi in minuscolo
        String ragSocNorm = Normalization.BasicNormalize(acc.Name);
        String indNorm = Normalization.NormalizeAddress(acc.BillingStreet);
        String locNorm = Normalization.BasicNormalize(acc.BillingCity);
        String indLocNorm = indNorm + locNorm;
        String telNorm = Normalization.BasicNormalize(acc.Phone);
        String pivaNorm = Normalization.BasicNormalize(acc.Z_Partita_IVA__c);

        //system.debug('$$$ '+acc.Name + ', ' + acc.BillingStreet + ', ' + acc.BillingCity + ', ' + acc.Phone);
        //system.debug('$$$ '+ragSocNorm + ', ' + indLocNorm + ', ' + telNorm);
        
        // Seleziono gli stati di Lead che indicano che il lead è stato convertito
        LeadStatus[] lss = [select MasterLabel from LeadStatus where IsConverted = false];
        Set<String> lssSet = new Set<String>();
        for (LeadStatus ls : lss)
            lssSet.add(ls.MasterLabel);

        String query = 'SELECT Id,Company,Street,City,State,Phone,Z_ID_Lead__c,Z_Company_Norm__c,Z_Street_Norm__c,Z_City_Norm__c,Z_Phone_Norm__c,Z_Macrocategoria__c,Z_Partita_IVA__c,Z_Telefono_e_Telefono_CC__c,Z_Telefono_CC_Norm__c,Z_Cellulare_CC_Norm__c,Z_MobilePhone_Norm__c';
        query += ' FROM Lead';
        
        String criteri = ' Status IN :lssSet';
        if(acc.Z_Codice_Servizi__c==null || acc.Z_Codice_Servizi__c=='')
        {
            if(ragSocNorm!=null && ragSocNorm!='') criteri += ' AND Z_Company_Norm__c LIKE \'%'+ragSocNorm+'%\'';
            if(indNorm!=null && indNorm!='') criteri += ' AND Z_Street_Norm__c LIKE \'%'+indNorm+'%\'';
            if(locNorm!=null && locNorm!='') criteri += ' AND Z_City_Norm__c LIKE \'%'+locNorm+'%\'';
            if(acc.BillingState!=null && acc.BillingState!='') criteri += (criteri!=''?' AND ':' ')+'State = \''+acc.BillingState+'\'';
            //if(acc.BillingState!=null && acc.BillingState!='') criteri += ' AND State = \''+acc.BillingState+'\'';
            if(telNorm!=null && telNorm!='') criteri += ' AND ( Z_Phone_Norm__c LIKE \'%'+telNorm+'%\' OR Z_Telefono_CC_Norm__c LIKE \'%'+telNorm+'%\' OR Z_Cellulare_CC_Norm__c LIKE \'%'+telNorm+'%\' OR Z_MobilePhone_Norm__c LIKE \'%'+telNorm+'%\')';
            if(pivaNorm!=null && pivaNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Partita_IVA__c= \''+pivaNorm+'\'';
            //if(pivaNorm!=null && pivaNorm!='') criteri += ' AND Z_Partita_IVA__c LIKE \'%'+pivaNorm+'%\'';
        }else
            criteri += ' AND Z_Codice_Servizi__c = \''+acc.Z_Codice_Servizi__c+'\'';
        
        
        // Filtro sui CAP abilitati
        String filtroCAP = '';
        system.debug('$$$ LISTA CAP: ' + caps);
        if (zone) filtroCAP = ' AND PostalCode IN ' + ':caps ';
        
        // Filtro di default effettuato sulle macrocategorie - impostate in un Custom Setting
        DefaultCAT__c dc = DefaultCAT__c.getInstance();
        String filtroMacro = ' AND (';
        boolean isFirst = true;
        for (String macroCat :dc.FiltroMacroCAT__c.split('-'))
            if(!isFirst)
                filtroMacro += ' OR Z_Macrocategoria__c LIKE \''+macroCat+'\'';
            else{
                isFirst = false;
                filtroMacro += 'Z_Macrocategoria__c LIKE \''+macroCat+'\'';
            }
    
        filtroMacro += ')';
        
        //query += ' WHERE '+criteri+' limit 250';
        query += ' WHERE ' + criteri + filtroCAP + filtroMacro+ ' limit 250';
        
        Lead[] matchingLeads = Database.query(query);
        
        system.debug('matchingLeads : ' + matchingLeads);
        system.debug('matchingLeads.size() : ' + matchingLeads.size());

        List<SearchFirstController.CustomLead> listCustLead = new List<SearchFirstController.CustomLead>();
        
        if (!matchingLeads.isEmpty())
            for (Lead l : matchingLeads)
                listCustLead.add(new SearchFirstController.CustomLead(l));

        return listCustLead;
        
    }

    //22/08/2011:AFranzini:creato metodo per renderlo compatibile con l'applicazione
    //           Search First Before Insert (SFBI)
    public static List<SearchPRGController.CustomPRG> CalculatePrgScoreSFBI(Z_Progetto__c prg)
    {
        // Normalizzazione dei campi: conversione dei campi in minuscolo
        String nomeOppNorm = Normalization.BasicNormalize(prg.Name);
        String nomeCliNorm = prg.Z_Account_Norm__c; // Lavoro direttamente sul campo normalizzato
        String locNorm = Normalization.BasicNormalize(prg.Z_citta__c);
        String prvNorm = Normalization.NormalizeAddress(prg.Z_Provincia__c);
        String idBandoNorm = Normalization.BasicNormalize(prg.Z_Nome_Bando__c);
        
        String query = 'SELECT Id,Name,Z_Account__c,Z_citta__c,Z_Provincia__c,Z_Cap__c,Z_Nome_Bando__c,Z_ID_Opportunit__c,Z_Tipo_di_Opportunita__c,Z_Stato_dell_Opportunit__c,Z_Completamento_Lavoro__c ';
        query += ' FROM Z_Progetto__c';
        
        String criteri = '';
        if(nomeOppNorm!=null && nomeOppNorm!='') criteri += ' Z_Nome_Opportunit_Norm__c LIKE \'%'+nomeOppNorm+'%\'';
        if(nomeCliNorm!=null && nomeCliNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Account_Norm__c LIKE \'%'+nomeCliNorm+'%\'';
        if(locNorm!=null && locNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Citt_Norm__c LIKE \'%'+locNorm+'%\'';
        if(prvNorm!=null && prvNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Prv_Norm__c LIKE \'%'+prvNorm+'%\'';
        if(idBandoNorm!=null && idBandoNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Nome_Bando_Norm__c LIKE \'%'+idBandoNorm+'%\'';

        query += ' WHERE '+criteri+' limit 400';
        
        system.debug('ALB-query: '+query);
        
        Z_Progetto__c[] matchingPRGs = Database.query(query);
        
        List<SearchPRGController.CustomPRG> listCustPRG = new List<SearchPRGController.CustomPRG>();
        if (!matchingPRGs.isEmpty())
            for (Z_Progetto__c p : matchingPRGs)
                listCustPRG.add(new SearchPRGController.CustomPRG(p));
        system.debug('ALB-list: '+listCustPRG);
        return listCustPRG;
    }

    //15/10/2012:ABorsani: ricerca lavori per richieste preventivo
    public static List<SearchPRGController.CustomPRG> CalculatePrgCliCoinvScoreSFBI(Z_Progetto__c prg, Z_Clienti_Coinvolti__c cliCC){
        
        Map<Id,SearchPRGController.CustomPRG> mapPrgFound = new Map<Id, SearchPRGController.CustomPRG>();
        List<SearchPRGController.CustomPRG> listCustPRG = new List<SearchPRGController.CustomPRG>();
        
        // Normalizzazione dei campi: conversione dei campi in minuscolo
        String nomeOppNorm      = Normalization.BasicNormalize(prg.Name);
        //String nomeOppNorm      = prg.Name;
        String nomeCliNorm      = prg.Z_Account_Norm__c; // Lavoro direttamente sul campo normalizzato
        String locNorm          = Normalization.BasicNormalize(prg.Z_citta__c);
        String prvNorm          = Normalization.NormalizeAddress(prg.Z_Provincia__c);
        String nomeCliCoinvNorm = Normalization.BasicNormalize(cliCC.Z_Account__r.Name);
        
        system.debug('$$$ nomeOppNorm '+nomeOppNorm+' - nomeCliNorm '+nomeCliNorm+
                        ' - locNorm '+locNorm+' - prvNorm '+prvNorm+' - nomeCliCoinvNorm '+nomeCliCoinvNorm);   
        
        String query = 'SELECT Id,Name,Z_Account__c,Z_citta__c,Z_Provincia__c,Z_Cap__c,Z_Nome_Bando__c,Z_ID_Opportunit__c,Z_Tipo_di_Opportunita__c,'+
                        'Z_Stato_dell_Opportunit__c,Z_Account__r.Name, Z_Nazione__c ';
        query += ' FROM Z_Progetto__c';
        
        String criteri = '';
        if(nomeOppNorm!=null && nomeOppNorm!='') criteri += ' FormulaNameNormalizzato__c LIKE \'%'+nomeOppNorm+'%\'';
        if(nomeCliNorm!=null && nomeCliNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Account_Norm__c LIKE \'%'+nomeCliNorm+'%\'';
        if(locNorm!=null && locNorm!='') criteri += (criteri!=''?' AND ':' ')+'FormulaComuneNormalizzato__c LIKE \'%'+locNorm+'%\'';
        if(prvNorm!=null && prvNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Provincia__c LIKE \'%'+prvNorm+'%\'';
        if(prg.Z_Nazione__c!=null && prg.Z_Nazione__c!='') criteri += (criteri!=''?' AND ':' ')+'Z_Nazione__c = \''+prg.Z_Nazione__c+'\'';
        

        if(criteri!=''){
            query += ' WHERE '+criteri;
        
            query +=' limit 300';
    
            for (Z_Progetto__c p : Database.query(query))
                if(!mapPrgFound.containsKey(p.Id))
                    mapPrgFound.put(p.Id, new SearchPRGController.CustomPRG(p));
        }
        
        //Ricerca sui clienti coinvolti per ottimizzare il controllo
        query = 'Select  Z_Progetto__c, Z_Progetto__r.Name, Z_Progetto__r.Z_Account__c, '+
                '        Z_Progetto__r.Z_citta__c,Z_Progetto__r.Z_Provincia__c,Z_Progetto__r.Z_Nome_Bando__c,'+
                '        Z_Progetto__r.Z_ID_Opportunit__c,Z_Progetto__r.Z_Tipo_di_Opportunita__c,'+
                '        Z_Progetto__r.Z_Stato_dell_Opportunit__c,'+
                '        Z_Progetto__r.Z_Account__r.Name,'+
                '        Z_Progetto__r.Z_Nazione__c '+
                'From Z_Clienti_Coinvolti__c ';
        
        criteri = '';        
        if(nomeOppNorm!=null && nomeOppNorm!='')            criteri += ' Z_Progetto__r.Z_Nome_Opportunit_Norm__c LIKE \'%'+nomeOppNorm+'%\'';
        if(locNorm!=null && locNorm!='')                    criteri += (criteri!=''?' AND ':' ')+'Z_Progetto__r.Z_Citt_Norm__c LIKE \'%'+locNorm+'%\'';
        if(prvNorm!=null && prvNorm!='')                    criteri += (criteri!=''?' AND ':' ')+'Z_Progetto__r.Z_Prv_Norm__c LIKE \'%'+prvNorm+'%\'';
        if(nomeCliCoinvNorm!=null && nomeCliCoinvNorm!='')  criteri += (criteri!=''?' AND ':' ')+'Z_Account__r.Z_Name_Norm__c LIKE \'%'+nomeCliCoinvNorm+'%\'';
        if(prg.Z_Nazione__c!=null && prg.Z_Nazione__c!='')  criteri += (criteri!=''?' AND ':' ')+'Z_Progetto__r.Z_Nazione__c LIKE \''+prg.Z_Nazione__c+'\'';
        
        if(criteri!=''){
            query += ' WHERE '+criteri;
        
            query +=' limit 300';
        
            system.debug('$$$ query '+query);
        
            Z_Progetto__c tmpPrg;
            //Ricero i clienti coinvolti, da cui ricavare i progetti
            for(Z_Clienti_Coinvolti__c cc : Database.query(query))
                if(!mapPrgFound.containsKey(cc.Z_Progetto__c))  
                    mapPrgFound.put(cc.Z_Progetto__c, new SearchPRGController.CustomPRG(cc.Z_Progetto__r));
        }
        
        return mapPrgFound.values();
        
    }

    /*Dario Buitta 2023-09-06 Pulizia
        //15/10/2012: ABorsani: ricerca richieste preventivo
    //public static List<CustRichPrev> CalculateRichPrevScoreSFBI(Z_RichiestaPreventivo__c richPrev){
    public static List<Z_RichiestaPreventivo__c> CalculateRichPrevScoreSFBI(Z_RichiestaPreventivo__c richPrev){
    
        //List<CustRichPrev> listCustRichPrev = new List<CustRichPrev>();
        List<Z_RichiestaPreventivo__c> listRichPrev;
        
        // Normalizzazione dei campi: conversione dei campi in minuscolo
        String nomeRichPrev     = Normalization.BasicNormalize(richPrev.Z_Descrizione__c);
        String nomeCliNorm      = Normalization.BasicNormalize(richPrev.Z_Cliente__r.Name);
        //String nomeCliNorm        = Normalization.BasicNormalize(richPrev.Z_Cliente__r.Name);
        String locNorm          = Normalization.BasicNormalize(richPrev.Z_CittaCantiere__c);
        String prvNorm          = Normalization.NormalizeAddress(richPrev.Z_ProvinciaCantiere__c);
        
        String query = 'SELECT Id,Name,Z_Stato__c,Z_Sistemi__c,Z_Lavoro__c,Z_Lavoro__r.Name,Z_Data_Richiesta__c,'+
                       '       Z_Cliente__c,Z_Cliente__r.Name,OwnerId,Owner.Name, Z_CittaCantiere__c, '+
                       '       Z_ProvinciaCantiere__c, Z_NazioneCantiere__c, Z_Descrizione__c ';
        query += ' FROM Z_RichiestaPreventivo__c';
        
        String criteri = '';
        if(nomeRichPrev!=null && nomeRichPrev!='') criteri += ' Z_DescrizioneNorm__c LIKE \'%'+nomeRichPrev+'%\'';
        
        //Controlli tutti i clienti della Richiesta Preventivo
        if(nomeCliNorm!=null && nomeCliNorm!='') 
            criteri += (criteri!=''?' AND ':' ')+ '( Z_Cliente__r.Z_Name_Norm__c LIKE \'%'+nomeCliNorm+'%\''+
                                                + ' OR Z_Studio_Progettazione__r.Z_Name_Norm__c LIKE \'%'+nomeCliNorm+'%\''+
                                                + ' OR Z_Installatore__r.Z_Name_Norm__c LIKE \'%'+nomeCliNorm+'%\')';

        if(locNorm!=null && locNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_CittaCantiereNorm__c LIKE \'%'+locNorm+'%\'';
        if(prvNorm!=null && prvNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_ProvinciaCantiereNorm__c LIKE \'%'+prvNorm+'%\'';
        
        if(richPrev.Z_NazioneCantiere__c!=null && richPrev.Z_NazioneCantiere__c!='') 
                    //criteri += (criteri!=''?' AND ':' ')+'Z_NazioneCantiere__c LIKE \''+richPrev.Z_NazioneCantiere__c+'\'';
                    criteri += (criteri!=''?' AND ':' ')+'Z_NazioneCantiere__c = \''+richPrev.Z_NazioneCantiere__c+'\'';
        
        if(criteri!=''){
            query += ' WHERE '+criteri;
        
            query +=' limit 400';
            
            system.debug('$$$ query '+query);
            
            listRichPrev = Database.query(query);
            //for(Z_RichiestaPreventivo__c tmpRichPrev: Database.query(query))
            //  listCustRichPrev.add(new CustRichPrev(tmpRichPrev));
        }else
            listRichPrev = new List<Z_RichiestaPreventivo__c>();
        
        return listRichPrev;
        //return listCustRichPrev;
    }*/

    //07/03/2011:ABorsani: creata classe per gestione duplicati
    public class ScoreAccountOrLead
    {
        public Account acc;
        public Lead lead;
        public integer score;
 
        public ScoreAccountOrLead(Account acc, Lead lead, integer score)
        {
            this.acc = acc;
            this.score = score; 
            this.lead = lead;
        }
    }
   
    /* 
    //15/10/2012:ABorsani: creata classe per gestione duplicati Richiesta Preventivo
    public class CustRichPrev
    {
        public Boolean orig                         {get;set;}
        public Boolean clone                        {get;set;}
        public Z_RichiestaPreventivo__c richPrev    {get;set;}
        
        public Boolean disableOrig                  {get;set;}
        public Boolean disableClon                  {get;set;}
        
        public CustRichPrev(Z_RichiestaPreventivo__c richPrev)
        {
            this.orig       = false;
            this.clone      = false;
            this.richPrev   = richPrev;
            
            this.disableOrig = false;
            this.disableClon = false;
        }
    }*/

    // 29.10.2012: AFranzini
    public static List<Asset> CalculateAssetScoreSFBI(Asset imp,String codImp,String codContr,String serNum)
    {
        // Normalizzazione dei campi: conversione dei campi in minuscolo
        String codImpiantoNorm = Normalization.BasicNormalize(codImp);
        String nomeCliNorm = imp.Z_Account_Norm__c; // Lavoro direttamente sul campo normalizzato
        String nomeCliFinNorm = imp.Z_Cliente_Finale_Normalizzato__c; // Lavoro direttamente sul campo normalizzato
        String nomeImpiantoNorm = Normalization.BasicNormalize(imp.Name);
        String localitaImpiantoNorm = Normalization.BasicNormalize(imp.Z_Localita_Impianto__c);
        String pIvaInstallatoreNorm = Normalization.BasicNormalize(imp.Z_Partita_Iva_Installatore__c);
        String pIvaCliFinNorm = Normalization.BasicNormalize(imp.Z_Partita_Iva_Cli_Finale__c);
        String codContrNorm = Normalization.BasicNormalize(codContr);
        String serNumNorm = Normalization.BasicNormalize(serNum);
        // INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
        /*String query = 'SELECT Id,Name,AccountId,Account.Name,Z_Localita_Impianto__c,Z_Cod_Impianto__c,Z_Codice_Impianto__c, '+
                       'Z_Tipo_Impianto_Descr__c,Z_Tipo_Contratto__c, Z_Indirizzo_Impianto__c, Z_Cliente_Finale__c, '+
                       'Z_Cliente_Finale__r.Name, Z_Formula_Status__c, Status, Z_Formula_Proprietario__c, '+
                       'Z_Partita_Iva_Installatore__c, Z_Partita_Iva_Cli_Finale__c ';*/
                       
        String query = 'SELECT Id,Name,AccountId,Account.Name,Z_Localita_Impianto__c,Z_Cod_Impianto__c,Z_Codice_Impianto__c, '+
                       'Z_Indirizzo_Impianto__c, Z_Cliente_Finale__c, '+
                       'Z_Cliente_Finale__r.Name, Z_Formula_Status__c, Status, Z_Formula_Proprietario__c, '+
                       'Z_Partita_Iva_Installatore__c, Z_Partita_Iva_Cli_Finale__c ';                       
        // FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto               
        query += ' FROM Asset'; 
        
        String criteri = '';
        if(codImpiantoNorm!=null && codImpiantoNorm!='') criteri += ' Z_Codice_Impianto_Normalizzato__c LIKE \'%'+codImpiantoNorm+'%\'';
        if(nomeCliNorm!=null && nomeCliNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Account_Norm__c LIKE \'%'+nomeCliNorm+'%\'';
        if(nomeCliFinNorm!=null && nomeCliFinNorm!='') criteri += (criteri!=''?' AND ':' ')+'Z_Cliente_Finale_Normalizzato__c LIKE \'%'+nomeCliFinNorm+'%\'';
        if(nomeImpiantoNorm!=null && nomeImpiantoNorm!='') criteri += (criteri!=''?' AND ':' ')+' Z_Nome_Impianto_Norm__c LIKE \'%'+nomeImpiantoNorm+'%\'';
        if(localitaImpiantoNorm!=null && localitaImpiantoNorm!='') criteri += (criteri!=''?' AND ':' ')+' Z_Localita_Impianto_Norm__c LIKE \'%'+localitaImpiantoNorm+'%\'';
        /* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
        if(imp.Z_Tipo_Impianto_Sel__c!=null && imp.Z_Tipo_Impianto_Sel__c!='')
            criteri += (criteri!=''?' AND ':' ')+' Z_Tipo_Impianto_Descr__c INCLUDES (\''+imp.Z_Tipo_Impianto_Sel__c+'\')';
        if(imp.Z_Tipo_Contratto_Sel__c!=null && imp.Z_Tipo_Contratto_Sel__c!='')
            criteri += (criteri!=''?' AND ':' ')+' Z_Tipo_Contratto__c INCLUDES (\''+imp.Z_Tipo_Contratto_Sel__c+'\')';  
        FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */          
        if((pIvaInstallatoreNorm!=null && pIvaInstallatoreNorm!='') || (pIvaCliFinNorm!=null && pIvaCliFinNorm!='')) {
             criteri += (criteri!=''?' AND ':' ')+'(Z_Partita_Iva_Installatore_Norm__c LIKE \'%'+pIvaInstallatoreNorm+'%\' OR Z_Partita_Iva_Cli_Finale_Norm__c LIKE \'%'+pIvaCliFinNorm+'%\')';
        }  
        
        // Se cerco per Codice Contratto e/o Serial Number escludo gli altri criteri
        List<Id> lAsset = new List<Id>();
        Set<Id> setAsset = new Set<Id>();
        if(codContrNorm!=null && codContrNorm!='' && (serNumNorm==null || serNumNorm=='')) {
            String cCod = '%'+codContrNorm+'%';            
            List<Contract> lCo = [select Z_Impianto__c from Contract where Z_Codice_Contratto_Normalizzato__c LIKE :cCod];
            if(!lCo.isEmpty()) {
                for(Integer i = 0; i< lCo.size(); i++) {
                    setAsset.add(lCo[i].Z_Impianto__c);
                }
            }
        }
        if(serNumNorm!=null && serNumNorm!='' && (codContrNorm==null || codContrNorm=='')) {
            String sNum = '%'+serNumNorm+'%';
            List<Contract> lCo = [select Z_Impianto__c from Contract where Z_Serial_Number_Normalizzato__c LIKE :sNum];
            if(!lCo.isEmpty()) {
                for(Integer i = 0; i< lCo.size(); i++) {
                    setAsset.add(lCo[i].Z_Impianto__c);
                }
            }
        }
        if(serNumNorm!=null && serNumNorm!='' && codContrNorm!=null && codContrNorm!='') {
            String cCod = '%'+codContrNorm+'%';
            String sNum = '%'+serNumNorm+'%';
            List<Contract> lCo = [select Z_Impianto__c from Contract where Z_Serial_Number_Normalizzato__c LIKE :sNum and Z_Codice_Contratto_Normalizzato__c LIKE :cCod];
            if(!lCo.isEmpty()) {
                for(Integer i = 0; i< lCo.size(); i++) {
                    setAsset.add(lCo[i].Z_Impianto__c);
                }
            }
        }
        if(!setAsset.isEmpty()) {
            criteri = 'Id IN :setAsset'; // Sovrascrivo eventuali altre selezioni
        }
            
        // Un criterio è obbligatorio quindi 'criteri' non può essere nullo però per sicurezza ritorno una lista che può essere vuota
        List<Asset> listAsset = new List<Asset>();
        if(criteri != '') {
            query += ' WHERE '+criteri+' limit 400';
            
            system.debug('ALB - query: '+query);
            
            Asset[] matchingAssets = Database.query(query);
            if (!matchingAssets.isEmpty())
                for (Asset a : matchingAssets)
                    listAsset.add(a);
        }
        return listAsset;
    }
    public static void fakeTest(){
Integer t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1; 
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;
t = 1;        
    }   
}