/*
 * Autore: Alessandro Carrega
 * Data: 20/03/2009
 *
 */
public class Normalization
{
    private static String[] charsToDelete = new String[]{'\\','|','!','"','#','$','%','.',' ','*','/','-','+','_','\'','#','@',']','[',':',';',',','^','?','=','(',')'};
    private static String[] addrCharsToDelete = new String[]{'Viale','Via','V.le','P.zza','Piazzale','Piazza','P.le','Vicolo','Strada','Corso','C.so'};
       
    // Normalizzazione standard, elimina i caratteri presenti in charsToDelete e pone tutti i caratteri in formato minuscolo
    public static String BasicNormalize(String text)
    {
        if (text != null)
        {
            text = text.trim().toLowerCase();
    
            for(String charToDelete : charsToDelete)
                text = text.replace(charToDelete,'');
        }

        return text;
    }
    
  
    // Normalizzazione estesa, elimina i caratteri presenti in charsToDelete e extCharsToDelete e pone tutti i caratteri in formato minuscolo
    public static String NormalizeAddress(String text)
    {
        if (text != null)
        {
            text = BasicNormalize(text);
            
            for(String charToDelete : addrCharsToDelete)
                text = text.replace(BasicNormalize(charToDelete),'');
        }
        return text;
    }
    
    static String[] charA = new String[]{'à','á','â','ã','å','ä','À','Á','Â','Ã','Ä','Å'};
    static String[] charE = new String[]{'È','É','Ê','Ë','é','ê','ë','è'};
    static String[] charI = new String[]{'Ì','Í','Î','Ï','ì','í','î','ï'};
    static String[] charO = new String[]{'Ò','Ó','Ô','Õ','Ö','ò','ó','ô','õ','ö'};
    static String[] charU = new String[]{'Ù','Ú','Û','Ü','ù','ú','û','ü'};
    static String[] charC = new String[]{'Ç','ç'};
    static String[] charN = new String[]{'Ñ','ñ'};
    
    //19/02/2013:ABorsani: Normalizzazione nome e cognome
    public static String NormalizeName(String text){
        
        if(text!=null){
            
            text = BasicNormalize(text);
            
            //Normalizzazione accenti e caratteri speciali
            for(String charToDelete : charA)
                text = text.replace(charToDelete,'a');
            
            for(String charToDelete : charE)
                text = text.replace(charToDelete,'e');
                
            for(String charToDelete : charI)
                text = text.replace(charToDelete,'i');
                
            for(String charToDelete : charO)
                text = text.replace(charToDelete,'o');
                
            for(String charToDelete : charU)
                text = text.replace(charToDelete,'u');
                
            for(String charToDelete : charC)
                text = text.replace(charToDelete,'c');
                
            for(String charToDelete : charN)
                text = text.replace(charToDelete,'n');
            
        }
        
        return text;
    }
    
}