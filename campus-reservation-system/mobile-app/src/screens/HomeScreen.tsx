import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  ScrollView,
  TouchableOpacity,
  RefreshControl,
  StatusBar,
  Dimensions,
} from 'react-native';
import LinearGradient from 'react-native-linear-gradient';
import Icon from 'react-native-vector-icons/MaterialIcons';
import { theme } from '../styles/theme';
import { StyleSheet } from 'react-native';

const { width } = Dimensions.get('window');

interface Stats {
  totalSpaces: number;
  availableSpaces: number;
  myReservations: number;
  todaySignins: number;
}

interface RecentReservation {
  id: number;
  spaceName: string;
  reservationTime: string;
  status: string;
  statusText: string;
}

const HomeScreen = ({ navigation }: any) => {
  const [refreshing, setRefreshing] = useState(false);
  const [currentTime, setCurrentTime] = useState('');
  const [greeting, setGreeting] = useState('');
  const [stats, setStats] = useState<Stats>({
    totalSpaces: 0,
    availableSpaces: 0,
    myReservations: 0,
    todaySignins: 0,
  });
  const [recentReservations, setRecentReservations] = useState<RecentReservation[]>([]);

  useEffect(() => {
    initPage();
    const timeInterval = setInterval(updateTime, 1000);
    return () => clearInterval(timeInterval);
  }, []);

  const initPage = () => {
    setGreeting(getGreeting());
    updateTime();
    loadStats();
    loadRecentReservations();
  };

  const getGreeting = () => {
    const hour = new Date().getHours();
    if (hour < 6) return '夜深了';
    if (hour < 9) return '早上好';
    if (hour < 12) return '上午好';
    if (hour < 14) return '中午好';
    if (hour < 18) return '下午好';
    if (hour < 22) return '晚上好';
    return '夜深了';
  };

  const updateTime = () => {
    const now = new Date();
    const timeString = now.toLocaleString('zh-CN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
    });
    setCurrentTime(timeString);
  };

  const loadStats = () => {
    // 模拟API调用
    setTimeout(() => {
      setStats({
        totalSpaces: 24,
        availableSpaces: 18,
        myReservations: 3,
        todaySignins: 12,
      });
    }, 500);
  };

  const loadRecentReservations = () => {
    setTimeout(() => {
      setRecentReservations([
        {
          id: 1,
          spaceName: '图书馆研讨室A',
          reservationTime: '今天 14:00-16:00',
          status: 'confirmed',
          statusText: '已确认',
        },
        {
          id: 2,
          spaceName: '多媒体教室B',
          reservationTime: '明天 09:00-11:00',
          status: 'pending',
          statusText: '待确认',
        },
      ]);
    }, 300);
  };

  const onRefresh = async () => {
    setRefreshing(true);
    await Promise.all([loadStats(), loadRecentReservations()]);
    setRefreshing(false);
  };

  const menuItems = [
    {
      icon: 'business',
      title: '空间预约',
      subtitle: '查看并预约空间',
      onPress: () => navigation.navigate('Spaces'),
    },
    {
      icon: 'event',
      title: '我的预约',
      subtitle: '管理预约记录',
      onPress: () => navigation.navigate('Reservations'),
    },
    {
      icon: 'qr-code-scanner',
      title: '扫码签到',
      subtitle: '快速签到入场',
      onPress: () => navigation.navigate('QRScan'),
    },
    {
      icon: 'person',
      title: '个人中心',
      subtitle: '账户设置管理',
      onPress: () => navigation.navigate('Profile'),
    },
  ];

  return (
    <View style={homeStyles.container}>
      <StatusBar barStyle="light-content" backgroundColor={theme.colors.primary} />
      
      <ScrollView
        style={homeStyles.scrollView}
        refreshControl={
          <RefreshControl refreshing={refreshing} onRefresh={onRefresh} />
        }
        showsVerticalScrollIndicator={false}
      >
        {/* 头部欢迎区域 */}
        <LinearGradient
          colors={theme.gradients.primary}
          style={homeStyles.header}
        >
          <View style={homeStyles.welcomeCard}>
            <Text style={homeStyles.welcomeTitle}>🏫 校园预约系统</Text>
            <Text style={homeStyles.welcomeSubtitle}>智能化空间管理平台</Text>
            <Text style={homeStyles.welcomeDesc}>{greeting}，欢迎使用！</Text>
            <Text style={homeStyles.currentTime}>{currentTime}</Text>
          </View>
        </LinearGradient>

        {/* 统计数据 */}
        <View style={homeStyles.statsSection}>
          <View style={homeStyles.statsGrid}>
            <View style={homeStyles.statItem}>
              <Text style={homeStyles.statNumber}>{stats.totalSpaces}</Text>
              <Text style={homeStyles.statLabel}>总空间数</Text>
            </View>
            <View style={homeStyles.statItem}>
              <Text style={homeStyles.statNumber}>{stats.availableSpaces}</Text>
              <Text style={homeStyles.statLabel}>可用空间</Text>
            </View>
            <View style={homeStyles.statItem}>
              <Text style={homeStyles.statNumber}>{stats.myReservations}</Text>
              <Text style={homeStyles.statLabel}>我的预约</Text>
            </View>
            <View style={homeStyles.statItem}>
              <Text style={homeStyles.statNumber}>{stats.todaySignins}</Text>
              <Text style={homeStyles.statLabel}>今日签到</Text>
            </View>
          </View>
        </View>

        {/* 功能菜单 */}
        <View style={homeStyles.menuSection}>
          <Text style={homeStyles.sectionTitle}>主要功能</Text>
          <View style={homeStyles.menuGrid}>
            {menuItems.map((item, index) => (
              <TouchableOpacity
                key={index}
                style={homeStyles.menuItem}
                onPress={item.onPress}
                activeOpacity={0.8}
              >
                <LinearGradient
                  colors={theme.gradients.primary}
                  style={homeStyles.menuIconWrapper}
                >
                  <Icon name={item.icon} size={24} color={theme.colors.surface} />
                </LinearGradient>
                <Text style={homeStyles.menuText}>{item.title}</Text>
                <Text style={homeStyles.menuDesc}>{item.subtitle}</Text>
              </TouchableOpacity>
            ))}
          </View>
        </View>

        {/* 最近预约 */}
        {recentReservations.length > 0 && (
          <View style={homeStyles.recentSection}>
            <Text style={homeStyles.sectionTitle}>最近预约</Text>
            <View style={homeStyles.recentList}>
              {recentReservations.map((item) => (
                <TouchableOpacity
                  key={item.id}
                  style={homeStyles.recentItem}
                  activeOpacity={0.8}
                >
                  <View style={homeStyles.recentInfo}>
                    <Text style={homeStyles.recentSpace}>{item.spaceName}</Text>
                    <Text style={homeStyles.recentTime}>{item.reservationTime}</Text>
                  </View>
                  <View style={[
                    homeStyles.recentStatus,
                    item.status === 'confirmed' 
                      ? homeStyles.statusSuccess 
                      : homeStyles.statusWarning
                  ]}>
                    <Text style={homeStyles.statusText}>{item.statusText}</Text>
                  </View>
                </TouchableOpacity>
              ))}
            </View>
          </View>
        )}

        {/* 快速操作 */}
        <View style={homeStyles.quickActions}>
          <TouchableOpacity
            style={homeStyles.quickButton}
            onPress={() => navigation.navigate('Spaces')}
            activeOpacity={0.8}
          >
            <LinearGradient
              colors={theme.gradients.primary}
              style={homeStyles.quickButtonGradient}
            >
              <Text style={homeStyles.quickButtonText}>快速预约</Text>
            </LinearGradient>
          </TouchableOpacity>
        </View>
      </ScrollView>
    </View>
  );
};

const homeStyles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: theme.colors.background,
  },
  scrollView: {
    flex: 1,
  },
  header: {
    paddingTop: 60,
    paddingHorizontal: theme.spacing.lg,
    paddingBottom: theme.spacing.xl,
  },
  welcomeCard: {
    backgroundColor: 'rgba(255, 255, 255, 0.15)',
    borderRadius: theme.borderRadius.xxl,
    padding: theme.spacing.xl,
    backdropFilter: 'blur(20px)',
  },
  welcomeTitle: {
    fontSize: theme.fontSize.xxxl,
    fontWeight: theme.fontWeight.bold,
    color: theme.colors.textLight,
    marginBottom: theme.spacing.sm,
  },
  welcomeSubtitle: {
    fontSize: theme.fontSize.lg,
    color: 'rgba(255, 255, 255, 0.9)',
    marginBottom: theme.spacing.md,
  },
  welcomeDesc: {
    fontSize: theme.fontSize.md,
    color: 'rgba(255, 255, 255, 0.8)',
    marginBottom: theme.spacing.sm,
  },
  currentTime: {
    fontSize: theme.fontSize.sm,
    color: 'rgba(255, 255, 255, 0.7)',
  },
  statsSection: {
    paddingHorizontal: theme.spacing.lg,
    marginTop: -theme.spacing.lg,
  },
  statsGrid: {
    flexDirection: 'row',
    backgroundColor: theme.colors.surface,
    borderRadius: theme.borderRadius.xl,
    padding: theme.spacing.lg,
    ...theme.shadows.medium,
  },
  statItem: {
    flex: 1,
    alignItems: 'center',
  },
  statNumber: {
    fontSize: theme.fontSize.xxl,
    fontWeight: theme.fontWeight.bold,
    color: theme.colors.primary,
    marginBottom: theme.spacing.xs,
  },
  statLabel: {
    fontSize: theme.fontSize.xs,
    color: theme.colors.textSecondary,
    textAlign: 'center',
  },
  menuSection: {
    padding: theme.spacing.lg,
  },
  sectionTitle: {
    fontSize: theme.fontSize.xl,
    fontWeight: theme.fontWeight.bold,
    color: theme.colors.text,
    marginBottom: theme.spacing.lg,
  },
  menuGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    justifyContent: 'space-between',
  },
  menuItem: {
    width: (width - theme.spacing.lg * 3) / 2,
    backgroundColor: theme.colors.surface,
    borderRadius: theme.borderRadius.xl,
    padding: theme.spacing.lg,
    alignItems: 'center',
    marginBottom: theme.spacing.md,
    ...theme.shadows.small,
  },
  menuIconWrapper: {
    width: 60,
    height: 60,
    borderRadius: 30,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: theme.spacing.md,
  },
  menuText: {
    fontSize: theme.fontSize.md,
    fontWeight: theme.fontWeight.semibold,
    color: theme.colors.text,
    marginBottom: theme.spacing.xs,
    textAlign: 'center',
  },
  menuDesc: {
    fontSize: theme.fontSize.xs,
    color: theme.colors.textSecondary,
    textAlign: 'center',
    lineHeight: 16,
  },
  recentSection: {
    paddingHorizontal: theme.spacing.lg,
    marginBottom: theme.spacing.lg,
  },
  recentList: {
    backgroundColor: theme.colors.surface,
    borderRadius: theme.borderRadius.xl,
    ...theme.shadows.small,
  },
  recentItem: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    padding: theme.spacing.lg,
    borderBottomWidth: 1,
    borderBottomColor: theme.colors.divider,
  },
  recentInfo: {
    flex: 1,
  },
  recentSpace: {
    fontSize: theme.fontSize.md,
    fontWeight: theme.fontWeight.medium,
    color: theme.colors.text,
    marginBottom: theme.spacing.xs,
  },
  recentTime: {
    fontSize: theme.fontSize.sm,
    color: theme.colors.textSecondary,
  },
  recentStatus: {
    paddingHorizontal: theme.spacing.sm,
    paddingVertical: theme.spacing.xs,
    borderRadius: theme.borderRadius.md,
  },
  statusSuccess: {
    backgroundColor: '#d4edda',
  },
  statusWarning: {
    backgroundColor: '#fff3cd',
  },
  statusText: {
    fontSize: theme.fontSize.xs,
    fontWeight: theme.fontWeight.medium,
  },
  quickActions: {
    paddingHorizontal: theme.spacing.lg,
    paddingBottom: theme.spacing.xxl,
  },
  quickButton: {
    borderRadius: theme.borderRadius.xl,
    overflow: 'hidden',
  },
  quickButtonGradient: {
    paddingVertical: theme.spacing.lg,
    alignItems: 'center',
  },
  quickButtonText: {
    fontSize: theme.fontSize.lg,
    fontWeight: theme.fontWeight.bold,
    color: theme.colors.textLight,
  },
});

export default HomeScreen;
