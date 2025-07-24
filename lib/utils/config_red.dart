import 'package:flutter/foundation.dart';

class Config {
  static String get apikey {
    if (kDebugMode) {
      
      return "https://bmflopwasyhxmabmykoh.supabase.co";
      
    } else if (kReleaseMode) {
      return "https://bmflopwasyhxmabmykoh.supabase.co";
    }
    return "no hay datos";
  }
  static String get anonKey{
    if(kDebugMode){
      
      return "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJtZmxvcHdhc3loeG1hYm15a29oIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE0Mjc5MjgsImV4cCI6MjA2NzAwMzkyOH0.fp5pWNtG8JOJfXRA1c7qVFnc_oC5tKoLZtbBVI7olmg";

    }
    else if(kReleaseMode){
      return "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJtZmxvcHdhc3loeG1hYm15a29oIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE0Mjc5MjgsImV4cCI6MjA2NzAwMzkyOH0.fp5pWNtG8JOJfXRA1c7qVFnc_oC5tKoLZtbBVI7olmg";
    }
    return "";
  }
}
