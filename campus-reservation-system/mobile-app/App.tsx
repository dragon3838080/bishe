import React, { useEffect } from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import { createStackNavigator } from '@react-navigation/stack';
import { StatusBar, Platform } from 'react-native';
import Icon from 'react-native-vector-icons/MaterialIcons';
import SplashScreen from 'react-native-splash-screen';

// 导入页面组件
import HomeScreen from './src/screens/HomeScreen';
import SpacesScreen from './src/screens/SpacesScreen';
import ReservationsScreen from './src/screens/ReservationsScreen';
import ProfileScreen from './src/screens/ProfileScreen';
import LoginScreen from './src/screens/LoginScreen';
import SpaceDetailScreen from './src/screens/SpaceDetailScreen';
import ReservationScreen from './src/screens/ReservationScreen';
import QRScanScreen from './src/screens/QRScanScreen';

// 导入主题和样式
import { theme } from './src/styles/theme';

const Tab = createBottomTabNavigator();
const Stack = createStackNavigator();

// 主标签导航
function MainTabs() {
  return (
    <Tab.Navigator
      screenOptions={({ route }) => ({
        tabBarIcon: ({ focused, color, size }) => {
          let iconName: string;

          switch (route.name) {
            case 'Home':
              iconName = 'home';
              break;
            case 'Spaces':
              iconName = 'business';
              break;
            case 'Reservations':
              iconName = 'event';
              break;
            case 'Profile':
              iconName = 'person';
              break;
            default:
              iconName = 'help';
          }

          return <Icon name={iconName} size={size} color={color} />;
        },
        tabBarActiveTintColor: theme.colors.primary,
        tabBarInactiveTintColor: theme.colors.textSecondary,
        tabBarStyle: {
          backgroundColor: theme.colors.surface,
          borderTopColor: theme.colors.border,
          paddingBottom: Platform.OS === 'ios' ? 20 : 5,
          height: Platform.OS === 'ios' ? 85 : 60,
        },
        headerStyle: {
          backgroundColor: theme.colors.primary,
        },
        headerTintColor: theme.colors.surface,
        headerTitleStyle: {
          fontWeight: 'bold',
        },
      })}
    >
      <Tab.Screen 
        name="Home" 
        component={HomeScreen} 
        options={{ 
          title: '首页',
          headerShown: false 
        }} 
      />
      <Tab.Screen 
        name="Spaces" 
        component={SpacesScreen} 
        options={{ title: '空间' }} 
      />
      <Tab.Screen 
        name="Reservations" 
        component={ReservationsScreen} 
        options={{ title: '预约' }} 
      />
      <Tab.Screen 
        name="Profile" 
        component={ProfileScreen} 
        options={{ title: '我的' }} 
      />
    </Tab.Navigator>
  );
}

// 主应用导航
function App(): JSX.Element {
  useEffect(() => {
    // 隐藏启动屏幕
    if (Platform.OS === 'android') {
      SplashScreen.hide();
    }
  }, []);

  return (
    <NavigationContainer>
      <StatusBar 
        barStyle="light-content" 
        backgroundColor={theme.colors.primary}
        translucent={false}
      />
      <Stack.Navigator
        screenOptions={{
          headerStyle: {
            backgroundColor: theme.colors.primary,
          },
          headerTintColor: theme.colors.surface,
          headerTitleStyle: {
            fontWeight: 'bold',
          },
        }}
      >
        <Stack.Screen 
          name="MainTabs" 
          component={MainTabs} 
          options={{ headerShown: false }} 
        />
        <Stack.Screen 
          name="Login" 
          component={LoginScreen} 
          options={{ 
            title: '登录',
            headerBackTitleVisible: false 
          }} 
        />
        <Stack.Screen 
          name="SpaceDetail" 
          component={SpaceDetailScreen} 
          options={{ 
            title: '空间详情',
            headerBackTitleVisible: false 
          }} 
        />
        <Stack.Screen 
          name="Reservation" 
          component={ReservationScreen} 
          options={{ 
            title: '预约空间',
            headerBackTitleVisible: false 
          }} 
        />
        <Stack.Screen 
          name="QRScan" 
          component={QRScanScreen} 
          options={{ 
            title: '扫码签到',
            headerBackTitleVisible: false 
          }} 
        />
      </Stack.Navigator>
    </NavigationContainer>
  );
}

export default App;
