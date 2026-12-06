import React, { useState } from "react";
import {
  SafeAreaView,
  ScrollView,
  StatusBar,
  StyleSheet,
  Text,
  TextInput,
  Pressable,
  View
} from "react-native";
import { createPlan, Plan } from "./src/agentPlanner";

export default function App() {
  const [request, setRequest] = useState("");
  const [plan, setPlan] = useState<Plan | null>(null);

  function handlePlan() {
    setPlan(createPlan(request));
  }

  return (
    <SafeAreaView style={styles.safe}>
      <StatusBar barStyle="light-content" />
      <ScrollView contentContainerStyle={styles.container}>
        <View style={styles.header}>
          <View style={styles.mark}><Text style={styles.markText}>W</Text></View>
          <Text style={styles.eyebrow}>WY ZEN / INTELLIGENCE WORKSPACE</Text>
          <Text style={styles.title}>NEXUS</Text>
          <Text style={styles.subtitle}>Uma intenção. Um plano claro. Controlo nas tuas mãos.</Text>
        </View>

        <View style={styles.panel}>
          <Text style={styles.label}>O QUE PRECISAS DE FAZER?</Text>
          <TextInput
            value={request}
            onChangeText={setRequest}
            placeholder="Ex.: Organiza um plano para estudar programação..."
            placeholderTextColor="#727b91"
            multiline
            style={styles.input}
            textAlignVertical="top"
          />
          <Pressable style={styles.button} onPress={handlePlan}>
            <Text style={styles.buttonText}>CRIAR PLANO <Text style={styles.arrow}>→</Text></Text>
          </Pressable>
        </View>

        {plan && (
          <View style={styles.result}>
            <Text style={styles.label}>PLANO DE TRABALHO</Text>
            <Text style={styles.summary}>{plan.summary}</Text>
            {plan.steps.map((step, index) => (
              <View key={step.id} style={styles.step}>
                <Text style={styles.stepNumber}>{String(index + 1).padStart(2, "0")}</Text>
                <View style={styles.stepCopy}>
                  <Text style={styles.stepTitle}>{step.title}</Text>
                  <Text style={styles.stepDetail}>{step.detail}</Text>
                  {step.requiresApproval && <Text style={styles.approval}>REQUER CONFIRMAÇÃO</Text>}
                </View>
              </View>
            ))}
            <Text style={styles.notice}>{plan.notice}</Text>
          </View>
        )}

        <Text style={styles.footer}>WY ZEN NEXUS · PRIMEIRA BASE · v0.1.0</Text>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: "#080b14" },
  container: { padding: 22, paddingTop: 34, paddingBottom: 48 },
  header: { alignItems: "center", marginBottom: 34 },
  mark: { width: 62, height: 62, borderRadius: 20, borderWidth: 1, borderColor: "#5869ff", alignItems: "center", justifyContent: "center", marginBottom: 18, backgroundColor: "#11182b" },
  markText: { color: "#aab4ff", fontSize: 34, fontWeight: "800" },
  eyebrow: { color: "#7f8cff", fontSize: 10, letterSpacing: 3, fontWeight: "700" },
  title: { color: "#f4f6ff", fontSize: 42, fontWeight: "900", letterSpacing: 8, marginTop: 7 },
  subtitle: { color: "#9aa3b8", fontSize: 14, textAlign: "center", marginTop: 9, lineHeight: 21 },
  panel: { backgroundColor: "#111726", borderColor: "#242d43", borderWidth: 1, borderRadius: 22, padding: 18 },
  label: { color: "#8492b5", fontSize: 10, fontWeight: "800", letterSpacing: 2 },
  input: { minHeight: 112, color: "#f4f6ff", fontSize: 16, lineHeight: 24, marginTop: 14, padding: 0 },
  button: { backgroundColor: "#5968ff", borderRadius: 13, padding: 16, alignItems: "center", marginTop: 16 },
  buttonText: { color: "#ffffff", fontWeight: "800", letterSpacing: 1 },
  arrow: { fontSize: 18 },
  result: { marginTop: 24, backgroundColor: "#101625", borderRadius: 22, borderWidth: 1, borderColor: "#242d43", padding: 18 },
  summary: { color: "#f3f5ff", fontSize: 17, fontWeight: "700", lineHeight: 25, marginTop: 14, marginBottom: 12 },
  step: { flexDirection: "row", borderTopWidth: 1, borderTopColor: "#252e43", paddingVertical: 16 },
  stepNumber: { color: "#7f8cff", fontSize: 13, fontWeight: "800", width: 38, paddingTop: 2 },
  stepCopy: { flex: 1 },
  stepTitle: { color: "#f1f3ff", fontSize: 15, fontWeight: "700" },
  stepDetail: { color: "#a0a9bd", fontSize: 13, lineHeight: 20, marginTop: 5 },
  approval: { color: "#f3c875", fontSize: 9, letterSpacing: 1.2, fontWeight: "800", marginTop: 8 },
  notice: { color: "#8792aa", fontSize: 11, lineHeight: 17, marginTop: 12 },
  footer: { color: "#535e75", fontSize: 9, letterSpacing: 1.4, textAlign: "center", marginTop: 30 }
});
