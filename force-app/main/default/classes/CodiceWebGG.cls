global class CodiceWebGG
{
/*
 *   getCodiceWebGG è il metodo che calcola il codice di abilitazione web per i nominativi afferenti a clienti GG.
 *   L'algoritmo concatena alla lettera T e 8 cifre generate casualmente
 *
 *   @return String: il codice univoco generato
 */
    webservice static String getCodiceWebGG()
    {
        String code = 'T';
        Integer len = 9; // è la lunghezza globale del codice web GG

        for(Integer i = 0; i < len - 1; i++)
        {
            String digit = String.valueOf(Math.random()).substring(2,3);
            code += digit;
        }

        // Controllo univocità
        Z_Codice_Web_GG__c cwgg = new Z_Codice_Web_GG__c();
        cwgg.Z_Codice_Web_GG__c = code;

        try
        {
            insert cwgg;
            return code;
        }
        catch(Exception e)
        {
            if (e.getMessage().contains('DUPLICATE_VALUE'))
            {
                system.debug('$$$ creato doppio codice Web GG: ' + code);
                return getCodiceWebGG();
            }
            else
                return code;
        }
    }

/*
 *   setCodiceWebGG è il metodo che imposta il codice di abilitazione web per i nominativi afferenti a clienti GG 
 *
 *   @param Contact c: il nominativo a cui assegnare un nuovo codice di abilitazione a patto che il cliente a cui è collegato sia un GG
 *   @return Boolean: false se il cliente non è GG
 */
    webservice static Boolean setCodiceWebGG(Contact c)
    {
        if (AccountUtilities.isAccGG(c.accountId)) // accountId è sicuramente non nullo perché campo obbligatorio 
        {
            c.Z_Cod_Abilitazione_Web_GG__c = getCodiceWebGG();
            update c;

            return true;
        }
        else
            return false;
    }
}